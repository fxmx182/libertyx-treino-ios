import XCTest
@testable import TreinoCore

final class EscolhasDoUsuarioTests: XCTestCase {
    private func exercicio(_ id: String, video: String? = nil) -> Exercicio {
        return Exercicio(id: id, nome: id, musculosPrimarios: [.peito], musculosSecundarios: [],
                         equipamentos: [.barra], nivel: .iniciante, execucao: [], dicas: [],
                         errosComuns: [], respiracao: "", video: video)
    }

    func testCriarRenomearEApagarLista() {
        var escolhas = EscolhasDoUsuario()
        let lista = escolhas.criarLista(nome: "  Treino A ")
        XCTAssertEqual(lista.nome, "Treino A")
        escolhas.renomearLista(lista.id, para: "Peito")
        XCTAssertEqual(escolhas.lista(lista.id)?.nome, "Peito")
        escolhas.renomearLista(lista.id, para: "   ")
        XCTAssertEqual(escolhas.lista(lista.id)?.nome, "Peito")
        escolhas.apagarLista(lista.id)
        XCTAssertTrue(escolhas.listas.isEmpty)
    }

    func testNomeVazioViraMinhaListaELongoEhCortado() {
        var escolhas = EscolhasDoUsuario()
        XCTAssertEqual(escolhas.criarLista(nome: " ").nome, "Minha lista")
        XCTAssertEqual(escolhas.criarLista(nome: String(repeating: "a", count: 90)).nome.count, 40)
    }

    func testAlternarPoeNoFimETira() {
        var escolhas = EscolhasDoUsuario()
        let id = escolhas.criarLista(nome: "A").id
        escolhas.alternar("x", naLista: id)
        escolhas.alternar("y", naLista: id)
        XCTAssertEqual(escolhas.lista(id)?.exercicios, ["x", "y"])
        escolhas.alternar("x", naLista: id)
        XCTAssertEqual(escolhas.lista(id)?.exercicios, ["y"])
    }

    func testTrocarDeLugar() {
        var escolhas = EscolhasDoUsuario()
        let id = escolhas.criarLista(nome: "A").id
        ["x", "saiu", "y"].forEach { escolhas.alternar($0, naLista: id) }
        escolhas.trocar("y", com: "x", naLista: id)
        XCTAssertEqual(escolhas.lista(id)?.exercicios, ["y", "saiu", "x"])
        escolhas.trocar("y", com: "nada", naLista: id)
        XCTAssertEqual(escolhas.lista(id)?.exercicios, ["y", "saiu", "x"])
    }

    func testOcultarTiraDoCatalogoMasNaoDaLista() {
        let catalogo = Catalogo(exercicios: [exercicio("a"), exercicio("b")])
        var escolhas = EscolhasDoUsuario()
        let id = escolhas.criarLista(nome: "A").id
        escolhas.alternar("a", naLista: id)
        escolhas.ocultar(["a"])
        XCTAssertEqual(escolhas.visiveis(catalogo.exercicios).map(\.id), ["b"])
        XCTAssertEqual(catalogo.exerciciosDa(lista: escolhas.lista(id)!).map(\.id), ["a"])
        escolhas.mostrar(["a"])
        XCTAssertFalse(escolhas.estaOculto("a"))
        escolhas.ocultar(["a", "b"])
        escolhas.mostrarTodos()
        XCTAssertTrue(escolhas.ocultos.isEmpty)
    }

    func testListaIgnoraIdQueSaiuDoCatalogoEMantemAOrdem() {
        let catalogo = Catalogo(exercicios: [exercicio("a"), exercicio("b")])
        let lista = ListaDeExercicios(nome: "A", exercicios: ["b", "sumiu", "a"])
        XCTAssertEqual(catalogo.exerciciosDa(lista: lista).map(\.id), ["b", "a"])
    }

    func testVaiEVoltaDoJSONEArquivoSemCampos() throws {
        var escolhas = EscolhasDoUsuario()
        escolhas.alternar("x", naLista: escolhas.criarLista(nome: "A").id)
        escolhas.ocultar(["z"])
        let dados = try JSONEncoder().encode(escolhas)
        XCTAssertEqual(try JSONDecoder().decode(EscolhasDoUsuario.self, from: dados), escolhas)
        XCTAssertEqual(try JSONDecoder().decode(EscolhasDoUsuario.self, from: Data("{}".utf8)),
                       EscolhasDoUsuario())
    }

    func testLinkDoVideo() {
        XCTAssertEqual(exercicio("a", video: "abcDEF123-_").linkDoVideo.absoluteString,
                       "https://www.youtube.com/watch?v=abcDEF123-_")
        let semVideo = exercicio("rosca")
        XCTAssertEqual(semVideo.linkDoVideo, semVideo.linkDeMaisVideos)
        XCTAssertEqual(exercicio("a", video: "curto").linkDoVideo.path, "/results")
        XCTAssertTrue(semVideo.linkDeMaisVideos.absoluteString
            .hasPrefix("https://www.youtube.com/results?search_query=rosca%20execu"))
    }
}
