import XCTest
@testable import TreinoCore

/// PedidoAoPersonal: o corpo do POST da tarefa 013 (20 mensagens, treinos dos
/// ultimos 7 dias, no maximo 30 itens).
final class PedidoAoPersonalTests: XCTestCase {
    private let calendario: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 0)!
        return c
    }()
    /// 2023-11-14T22:13:20Z: o dia `base` em UTC cai em 14 de novembro de 2023.
    private let base = Date(timeIntervalSince1970: 1_700_000_000)

    /// Um dia a partir do inicio do dia `base`, em UTC.
    private func emDia(_ dia: Int) -> Date {
        return calendario.startOfDay(for: base).addingTimeInterval(Double(dia) * 86_400)
    }

    private func conversa(com textos: [(PapelDoChat, String)]) -> Conversa {
        var conversa = Conversa()
        for (indice, par) in textos.enumerated() {
            conversa.acrescentar(MensagemDoChat(papel: par.0, texto: par.1,
                                               data: emDia(0).addingTimeInterval(Double(indice))))
        }
        return conversa
    }

    private func historico(com dias: [Int], series: [SerieFeita] = []) -> Historico {
        var h = Historico()
        for dia in dias {
            h.adicionar(RegistroDeExercicio(exercicioID: "Supino reto", nomeDoExercicio: "Supino reto",
                                            data: emDia(dia), series: series, duracao: 600))
        }
        return h
    }

    private func montarPedido(_ conversa: Conversa?, _ historico: Historico) -> PedidoAoPersonal {
        return PedidoAoPersonal.montar(conversa: conversa, perfil: PerfilDoAluno(),
                                       historico: historico, em: emDia(0), calendario: calendario)
    }

    private func serie(_ numero: Int, repeticoes: Int?, peso: Double?) -> SerieFeita {
        return SerieFeita(numero: numero, repeticoes: repeticoes, peso: peso, horario: emDia(0))
    }

    // MARK: - Mensagens

    func testSoAsUltimasVinteMensagens() {
        let textos: [(PapelDoChat, String)] = (1...25).map {
            ($0 % 2 == 1 ? PapelDoChat.usuario : .personal, "m\($0)")
        }
        let pedido = montarPedido(conversa(com: textos), Historico())
        XCTAssertEqual(pedido.mensagens.count, PedidoAoPersonal.mensagensMaximas)
        XCTAssertEqual(pedido.mensagens.first?.texto, "m6")
        XCTAssertEqual(pedido.mensagens.last?.texto, "m25")
        XCTAssertEqual(pedido.mensagens.last?.papel, .usuario)
    }

    func testRespostasNoFimeMensagemVaziaSaem() {
        let conversa = conversa(com: [(.usuario, "m1"), (.personal, "  "), (.usuario, "m2"), (.personal, "oi")])
        XCTAssertEqual(montarPedido(conversa, Historico()).mensagens.map(\.texto), ["m1", "m2"])
    }

    func testConversaNilDaCorpoSemMensagem() {
        let pedido = montarPedido(nil, Historico())
        XCTAssertTrue(pedido.mensagens.isEmpty)
        XCTAssertTrue(pedido.treinosRecentes.isEmpty)
    }

    // MARK: - Treinos

    func testSoOsUltimosSeteDias() {
        let treino = montarPedido(nil, historico(com: [0, -6, -7, -8, -30])).treinosRecentes
        XCTAssertEqual(treino.map(\.data), ["2023-11-14", "2023-11-08", "2023-11-07"],
                       "sete dias contam de ponta a ponta; o oitavo sai")
    }

    func testNoMaximoTrintaItens() {
        let treino = montarPedido(nil, historico(com: Array(repeating: 0, count: 35))).treinosRecentes
        XCTAssertEqual(treino.count, PedidoAoPersonal.treinosMaximos)
    }

    func testSeriesRepeticoesMediaEVolumeSomado() throws {
        let series = [serie(1, repeticoes: 10, peso: 40), serie(2, repeticoes: 8, peso: 50),
                      serie(3, repeticoes: nil, peso: nil)]
        let treino = try XCTUnwrap(montarPedido(nil, historico(com: [0], series: series)).treinosRecentes.first)
        XCTAssertEqual(treino.exercicio, "Supino reto")
        XCTAssertEqual(treino.series, 3)
        XCTAssertEqual(treino.repeticoes, 9, "media de 10 e 8")
        XCTAssertEqual(treino.volumeKg, 800)
        XCTAssertEqual(treino.data, "2023-11-14")
    }

    func testSemRepeticaoENenhumVolume() throws {
        let treino = try XCTUnwrap(montarPedido(nil, historico(com: [0], series: [serie(1, repeticoes: nil, peso: nil)]))
            .treinosRecentes.first)
        XCTAssertEqual(treino.series, 1)
        XCTAssertNil(treino.repeticoes)
        XCTAssertNil(treino.volumeKg)
    }

    // MARK: - Corpo

    func testCorpoTemAsTresChavesDoServidor() throws {
        let pedido = PedidoAoPersonal.montar(conversa: nil, perfil: PerfilDoAluno(nome: "Ana", idade: 34),
                                             historico: Historico(), em: emDia(0), calendario: calendario)
        let objeto = try XCTUnwrap(JSONSerialization.jsonObject(with: pedido.codificar()) as? [String: Any])
        XCTAssertEqual(Set(objeto.keys), Set(["mensagens", "perfil", "treinosRecentes"]))

        let perfil = try XCTUnwrap(objeto["perfil"] as? [String: Any])
        XCTAssertEqual(Set(perfil.keys), Set(["nome", "idade"]), "o que falta nao vai")
        XCTAssertEqual(perfil["nome"] as? String, "Ana")
    }
}