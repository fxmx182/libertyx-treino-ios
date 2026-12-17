import XCTest
@testable import TreinoCore

/// Historico: ordem, agrupamento por dia, dias seguidos e ultimo registro.
/// Calendario gregoriano em UTC fixo, para nao depender do fuso da maquina.
final class HistoricoTests: XCTestCase {
    private let calendario: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 0)!
        return c
    }()
    private let base = Date(timeIntervalSince1970: 1_700_000_000)

    /// `hora` em horas a partir do inicio do dia `dia`, em UTC.
    private func emDia(_ dia: Int, hora: Int = 12) -> Date {
        return calendario.startOfDay(for: base)
            .addingTimeInterval(Double(dia) * 86_400 + Double(hora) * 3_600)
    }

    private func registro(exercicioID: String, dia: Int, hora: Int = 12) -> RegistroDeExercicio {
        let data = emDia(dia, hora: hora)
        return RegistroDeExercicio(exercicioID: exercicioID, nomeDoExercicio: exercicioID,
                                   data: data, series: [SerieFeita(numero: 1, repeticoes: 10, peso: 40, horario: data)],
                                   duracao: 600)
    }

    private func historico(_ registros: [RegistroDeExercicio]) -> Historico {
        var h = Historico()
        for r in registros { h.adicionar(r) }
        return h
    }

    func testAdicionarMantemOMaisNovoPrimeiro() {
        let h = historico([registro(exercicioID: "a", dia: 0, hora: 8),
                           registro(exercicioID: "b", dia: 1, hora: 20),
                           registro(exercicioID: "c", dia: 0, hora: 15)])
        XCTAssertEqual(h.registros.map(\.exercicioID), ["b", "c", "a"])
    }

    func testPorDiaAgrupadoDoMaisNovoParaOMaisAntigo() {
        let h = historico([registro(exercicioID: "a", dia: 0, hora: 8),
                           registro(exercicioID: "b", dia: 0, hora: 18),
                           registro(exercicioID: "c", dia: 2, hora: 9)])
        let dias = h.porDia(calendario: calendario)
        XCTAssertEqual(dias.count, 2)
        XCTAssertEqual(dias[0].dia, calendario.startOfDay(for: emDia(2)))
        XCTAssertEqual(dias[0].registros.map(\.exercicioID), ["c"])
        XCTAssertEqual(dias[1].dia, calendario.startOfDay(for: emDia(0)))
        XCTAssertEqual(dias[1].registros.map(\.exercicioID), ["b", "a"], "dentro do dia, mais novo primeiro")
    }

    func testFeitosNoDia() {
        let h = historico([registro(exercicioID: "a", dia: 0, hora: 8),
                           registro(exercicioID: "b", dia: 1, hora: 20),
                           registro(exercicioID: "c", dia: 0, hora: 15)])
        XCTAssertEqual(h.feitosNoDia(emDia(0), calendario: calendario).map(\.exercicioID), ["c", "a"])
        XCTAssertEqual(h.feitosNoDia(emDia(1), calendario: calendario).map(\.exercicioID), ["b"])
        XCTAssertEqual(h.feitosNoDia(emDia(5), calendario: calendario), [])
    }

    func testDiasSeguidosContaDeHoje() {
        let h = historico([registro(exercicioID: "a", dia: 0),
                           registro(exercicioID: "b", dia: 1),
                           registro(exercicioID: "c", dia: 2)])
        XCTAssertEqual(h.diasSeguidos(ate: emDia(2), calendario: calendario), 3)
    }

    func testDiasSeguidosAceitaOntemComoPonta() {
        let h = historico([registro(exercicioID: "a", dia: 0),
                           registro(exercicioID: "b", dia: 1),
                           registro(exercicioID: "c", dia: 2)])
        XCTAssertEqual(h.diasSeguidos(ate: emDia(3), calendario: calendario), 3, "hoje sem treino nao quebra a sequencia")
    }

    func testDiasSeguidosParaQuandoTemBuraco() {
        let h = historico([registro(exercicioID: "a", dia: 0),
                           registro(exercicioID: "b", dia: 3)])
        XCTAssertEqual(h.diasSeguidos(ate: emDia(3), calendario: calendario), 1)
        XCTAssertEqual(h.diasSeguidos(ate: emDia(4), calendario: calendario), 1, "ontem (dia 3) tem registro")
        XCTAssertEqual(h.diasSeguidos(ate: emDia(5), calendario: calendario), 0, "hoje e ontem vazios")
    }

    func testDiasSeguidosDeHistoricoVazio() {
        XCTAssertEqual(Historico().diasSeguidos(ate: emDia(1), calendario: calendario), 0)
    }

    func testUltimoRegistroDoExercicio() throws {
        let h = historico([registro(exercicioID: "a", dia: 5),
                           registro(exercicioID: "b", dia: 4),
                           registro(exercicioID: "a", dia: 2)])
        let ultimoDeA = try XCTUnwrap(h.ultimoRegistro(de: "a"))
        XCTAssertEqual(ultimoDeA.exercicioID, "a")
        XCTAssertEqual(ultimoDeA.data, emDia(5), "pega o mais novo de cada exercicio")
        XCTAssertEqual(try XCTUnwrap(h.ultimoRegistro(de: "b")).data, emDia(4))
        XCTAssertNil(h.ultimoRegistro(de: "zzz"))
    }

    func testCodificarEDecodificar() throws {
        let h = historico([registro(exercicioID: "a", dia: 0), registro(exercicioID: "b", dia: 1)])
        let volta = try Historico.decodificar(h.codificar())
        XCTAssertEqual(volta, h)
    }

    func testRegistroNasceDeUmaSessaoRealizada() throws {
        var sessao = SessaoDeExercicio(exercicioID: "supino-reto", totalDeSeries: 2, descanso: 60, inicio: emDia(0, hora: 9))
        sessao.concluirSerie(repeticoes: 10, peso: 40, em: emDia(0, hora: 9))
        sessao.pularDescanso(em: emDia(0, hora: 9))
        sessao.concluirSerie(repeticoes: 8, peso: 40, em: emDia(0, hora: 10))

        let registro = RegistroDeExercicio(sessao: sessao, nome: "Supino reto")
        XCTAssertEqual(registro.exercicioID, "supino-reto")
        XCTAssertEqual(registro.nomeDoExercicio, "Supino reto")
        XCTAssertEqual(registro.data, emDia(0, hora: 10))
        XCTAssertEqual(registro.duracao, 3_600, accuracy: 1e-9)
        XCTAssertEqual(registro.series, sessao.series)
    }
}