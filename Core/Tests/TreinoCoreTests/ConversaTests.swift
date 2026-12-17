import XCTest
@testable import TreinoCore

/// MensagemDoChat e Conversa: titulo automatico, ordem das mensagens e previa.
final class ConversaTests: XCTestCase {
    private let agora = Date(timeIntervalSince1970: 1_700_000_000)

    private func mensagem(_ papel: PapelDoChat, _ texto: String, em delta: TimeInterval = 0) -> MensagemDoChat {
        return MensagemDoChat(papel: papel, texto: texto, data: agora.addingTimeInterval(delta))
    }

    // MARK: - MensagemDoChat

    func testTextoLimpoTiraEspacoDasPontas() {
        XCTAssertEqual(MensagemDoChat(papel: .usuario, texto: "  oi! ").textoLimpo, "oi!")
        XCTAssertNil(MensagemDoChat(papel: .usuario, texto: "   \n ").textoLimpo, "so espaco nao vale")
    }

    func testPapelTemOSValoresCrusDoServidor() {
        XCTAssertEqual(PapelDoChat.usuario.rawValue, "usuario")
        XCTAssertEqual(PapelDoChat.personal.rawValue, "personal")
    }

    // MARK: - Titulo

    func testTituloVemDaPrimeiraMensagemDoUsuario() {
        var conversa = Conversa()
        conversa.acrescentar(mensagem(.personal, "Ola! Como vai?"))
        XCTAssertEqual(conversa.titulo, Conversa.tituloPadrao, "resposta do personal nao da titulo")

        conversa.acrescentar(mensagem(.usuario, "Monte um treino de 4 dias"))
        XCTAssertEqual(conversa.titulo, "Monte um treino de 4 dias")
    }

    func testTituloNaoMudaNasMensagensDepois() {
        var conversa = Conversa()
        conversa.acrescentar(mensagem(.usuario, "Primeira pergunta"))
        conversa.acrescentar(mensagem(.usuario, "E depois desta?"))
        XCTAssertEqual(conversa.titulo, "Primeira pergunta")
    }

    func testTituloCortaEmQuarentaSemQuebrarPalavra() {
        let texto = "Monte um treino de quatro dias para hipertrofia"
        let titulo = Conversa.tituloAutomatico(texto)
        XCTAssertEqual(titulo, "Monte um treino de quatro dias para…")
        XCTAssertLessThanOrEqual(titulo.count, Conversa.tituloMaximo)
        XCTAssertTrue(titulo.hasSuffix("…"))
        for palavra in titulo.dropLast().split(separator: " ") {
            XCTAssertTrue(texto.contains(palavra), "nao pode quebrar a palavra \(palavra)")
        }
    }

    func testPalavraSozinhaCortaNoMeio() {
        let titulo = Conversa.tituloAutomatico("SupinoInclinadoComHalteresEBarraExtraLonga")
        XCTAssertEqual(titulo.count, Conversa.tituloMaximo)
        XCTAssertTrue(titulo.hasSuffix("…"))
    }

    func testTituloCurtoNaoGanhaReticiencia() {
        XCTAssertEqual(Conversa.tituloAutomatico("Cardapio para emagrecer"), "Cardapio para emagrecer")
        XCTAssertEqual(Conversa.tituloAutomatico(String(repeating: "a", count: Conversa.tituloMaximo)),
                       String(repeating: "a", count: Conversa.tituloMaximo))
    }

    func testTituloTiraQuebraDeLinhaEEspacosRepetidos() {
        XCTAssertEqual(Conversa.tituloAutomatico("Monte um\n\nTreino de 4 dias"), "Monte um")
        XCTAssertEqual(Conversa.tituloAutomatico("Quanta   proteina?"), "Quanta proteina?")
        XCTAssertEqual(Conversa.tituloAutomatico("  Com dor no joelho  "), "Com dor no joelho")
    }

    // MARK: - Mensagens e previa

    func testMensagensFicamEmOrdemEADataAnda() {
        var conversa = Conversa(criadaEm: agora, atualizadaEm: agora)
        XCTAssertEqual(conversa.ultimaMensagem, nil)
        XCTAssertNil(conversa.previa)

        conversa.acrescentar(mensagem(.usuario, "Oi", em: 0))
        conversa.acrescentar(mensagem(.personal, "Oi!", em: 5))
        XCTAssertEqual(conversa.mensagens.map(\.papel), [.usuario, .personal])
        XCTAssertEqual(conversa.atualizadaEm, agora.addingTimeInterval(5))
        XCTAssertEqual(conversa.previa, "Oi!")
    }

    func testPreviaLimpaMarkdownEEJuntaLinhas() {
        var conversa = Conversa()
        conversa.acrescentar(mensagem(.personal, "- Serie 1\n- Serie 2"))
        XCTAssertEqual(conversa.previa, "Serie 1 · Serie 2")

        conversa.acrescentar(mensagem(.personal, "**Treino de peito**\n\n- Supino"))
        XCTAssertEqual(conversa.previa, "Treino de peito · Supino")
    }

    func testConversaCodificaEVoltaIgual() throws {
        var conversa = Conversa()
        conversa.acrescentar(mensagem(.usuario, "Quanto de proteina?", em: 0))
        conversa.acrescentar(mensagem(.personal, "1,6 g/kg", em: 30))

        let dados = try JSONEncoder().encode(conversa)
        let volta = try JSONDecoder().decode(Conversa.self, from: dados)
        XCTAssertEqual(volta, conversa)
    }
}