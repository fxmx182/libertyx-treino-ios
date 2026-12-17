import XCTest
@testable import TreinoCore

/// ArquivoDeConversas: ordem (mais recente primeiro), nova, apagar, o streaming
/// e o arquivo em JSON.
final class ArquivoDeConversasTests: XCTestCase {
    private let agora = Date(timeIntervalSince1970: 1_700_000_000)

    private func mensagem(_ papel: PapelDoChat, _ texto: String, em delta: TimeInterval = 0) -> MensagemDoChat {
        return MensagemDoChat(papel: papel, texto: texto, data: agora.addingTimeInterval(delta))
    }

    private func conversa(titulo: String, em delta: TimeInterval) -> Conversa {
        var conversa = Conversa(titulo: titulo, criadaEm: agora.addingTimeInterval(delta),
                                atualizadaEm: agora.addingTimeInterval(delta))
        conversa.acrescentar(mensagem(.usuario, titulo, em: delta))
        return conversa
    }

    func testNovaVaiParaOTopo() {
        var arquivo = ArquivoDeConversas()
        arquivo.acrescentar(mensagem(.usuario, "Oi"))
        XCTAssertEqual(arquivo.conversas.count, 1, "acrescentar sem conversa cria uma")

        let nova = arquivo.nova(em: agora.addingTimeInterval(10))
        XCTAssertEqual(arquivo.conversas.count, 2)
        XCTAssertEqual(arquivo.conversas.first?.id, nova.id)
        XCTAssertEqual(nova.titulo, Conversa.tituloPadrao)
        XCTAssertTrue(nova.mensagens.isEmpty)
    }

    func testMensagemVaiParaAConversaMaisRecente() {
        var arquivo = ArquivoDeConversas()
        arquivo.nova(em: agora)
        arquivo.acrescentar(mensagem(.usuario, "Oi"))
        XCTAssertEqual(arquivo.conversas.first?.mensagens.first?.texto, "Oi")
        XCTAssertEqual(arquivo.conversas.first?.titulo, "Oi")
    }

    func testConversaMaisAntigaQueRecebeMensagemSobeParaOTopo() {
        var arquivo = ArquivoDeConversas()
        let antiga = arquivo.nova(em: agora)
        _ = arquivo.nova(em: agora.addingTimeInterval(60))

        XCTAssertTrue(arquivo.acrescentar(mensagem(.usuario, "Voltando ao assunto", em: 90), na: antiga.id))
        XCTAssertEqual(arquivo.conversas.first?.id, antiga.id)
        XCTAssertEqual(arquivo.conversas.first?.atualizadaEm, agora.addingTimeInterval(90))
    }

    func testAcrescentarEmConversaQueNaoExisteDevolveFalse() {
        var arquivo = ArquivoDeConversas()
        arquivo.nova(em: agora)
        XCTAssertFalse(arquivo.acrescentar(mensagem(.usuario, "Oi"), na: UUID()))
        arquivo.atualizarUltimaDoPersonal(texto: "x", na: UUID())
        XCTAssertEqual(arquivo.conversas.first?.mensagens.count, 0)
    }

    func testApagarTiraAConversa() {
        var arquivo = ArquivoDeConversas()
        let uma = arquivo.nova(em: agora)
        let duas = arquivo.nova(em: agora.addingTimeInterval(5))
        arquivo.apagar(id: uma.id)
        XCTAssertEqual(arquivo.conversas.map(\.id), [duas.id])
        XCTAssertNil(arquivo.conversa(uma.id))
    }

    // MARK: - Streaming

    func testStreamingEscreveNaUltimaMensagemDoPersonal() {
        var arquivo = ArquivoDeConversas()
        arquivo.nova(em: agora)
        arquivo.acrescentar(mensagem(.usuario, "Monte um treino"))
        arquivo.atualizarUltimaDoPersonal(texto: "Claro", em: agora.addingTimeInterval(1))
        arquivo.atualizarUltimaDoPersonal(texto: "Claro, vamos", em: agora.addingTimeInterval(2))

        XCTAssertEqual(arquivo.conversas.first?.mensagens.count, 2, "so uma resposta, nao uma por pedaco")
        XCTAssertEqual(arquivo.conversas.first?.mensagens.last?.papel, .personal)
        XCTAssertEqual(arquivo.conversas.first?.mensagens.last?.texto, "Claro, vamos")
        XCTAssertEqual(arquivo.conversas.first?.atualizadaEm, agora.addingTimeInterval(2))
    }

    func testStreamingNaConversaDeUmId() {
        var arquivo = ArquivoDeConversas()
        let aberta = arquivo.nova(em: agora)
        _ = arquivo.nova(em: agora.addingTimeInterval(100))
        arquivo.acrescentar(mensagem(.usuario, "Oi", em: 101), na: aberta.id)

        arquivo.atualizarUltimaDoPersonal(texto: "Oi!", na: aberta.id, em: agora.addingTimeInterval(102))
        XCTAssertEqual(arquivo.conversas.first?.id, aberta.id)
        XCTAssertEqual(arquivo.conversas.first?.mensagens.last?.texto, "Oi!")
    }

    func testStreamingEmArquivoVazioNaoQuebra() {
        var arquivo = ArquivoDeConversas()
        arquivo.atualizarUltimaDoPersonal(texto: "sozinho")
        XCTAssertTrue(arquivo.conversas.isEmpty)
    }

    // MARK: - Arquivo

    func testArquivoCodificaEVoltaIgual() throws {
        var arquivo = ArquivoDeConversas()
        let antiga = arquivo.nova(em: agora)
        arquivo.acrescentar(mensagem(.usuario, "Oi"), na: antiga.id, em: agora)
        let recente = arquivo.nova(em: agora.addingTimeInterval(3600))

        let volta = try ArquivoDeConversas.decodificar(arquivo.codificar())
        XCTAssertEqual(volta, arquivo)
        XCTAssertEqual(volta.conversas.map(\.id), [recente.id, antiga.id])
    }
}