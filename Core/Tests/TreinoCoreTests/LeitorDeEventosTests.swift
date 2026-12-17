import XCTest
@testable import TreinoCore

/// LeitorDeEventos: as linhas do stream do servidor viram eventos, na ordem.
final class LeitorDeEventosTests: XCTestCase {
    /// O que o leitor devolve para cada linha (linha sem evento sai da lista).
    private func eventos(_ linhas: [String]) -> [EventoDoPersonal] {
        var leitor = LeitorDeEventos()
        return linhas.compactMap { leitor.processar($0) }
    }

    func testPedacosDeTextoVemNaOrdem() {
        XCTAssertEqual(eventos(["data: {\"texto\":\"Claro\"}", "data: {\"texto\":", "o\"}"]),
                       [.texto("Claro")])
    }

    func testStreamCompletoDoServidor() {
        let linhas = [
            "",                                  // separador entre eventos
            "data: {\"texto\":\"- Serie 1\"}",
            "",
            "data: {\"texto\":\"\\n- Descanso 90s\"}",
            "",
            "data: {\"fim\":true}",
            "",
        ]
        XCTAssertEqual(eventos(linhas), [.texto("- Serie 1"), .texto("\n- Descanso 90s"), .fim])
    }

    func testFimENaoDevolveMaisNada() {
        XCTAssertEqual(eventos(["data: {\"fim\":true}", "data: {\"texto\":\"depois\"}"]), [.fim])
    }

    func testErroDeixeDeLer() {
        let linhas = ["data: {\"texto\":\"oi\"}", "data: {\"erro\":\"A IA caiu\"}", "data: {\"fim\":true}"]
        XCTAssertEqual(eventos(linhas), [.texto("oi"), .erro("A IA caiu")])
    }

    func testLinhaQueNaoEEventoEIgnorada() {
        let ignoradas = ["", "   ", ": keep-alive", "event: mensagem", "id: 7", "retry: 3000",
                         "data:", "data:   ", "data: {json quebrado", "data: [DONE]",
                         "data: {\"uso\":1}", "data: {\"texto\":\"\"}", "data: {\"fim\":false}"]
        XCTAssertEqual(eventos(ignoradas), [])
    }

    func testLinhaQuebradaNadaDevolve() {
        // JSON sem fechar as chaves e "data:" sem corpo sao linhas quebradas:
        // o leitor ignora (nao lanca erro) e o texto nao sai.
        XCTAssertEqual(eventos(["data: {\"tex", "o\":\"oi\"", "data: {\"texto\":\"oi\""]), [])
    }

    func testTextoComEspacoSePreserva() {
        XCTAssertEqual(eventos(["data: {\"texto\":\" olá \"}"]), [.texto(" olá ")])
    }
}