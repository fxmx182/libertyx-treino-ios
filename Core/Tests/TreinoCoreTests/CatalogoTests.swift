import XCTest
@testable import TreinoCore

final class CatalogoTests: XCTestCase {
    private func exemplo(id: String, nome: String,
                         primarios: [GrupoMuscular], equipamentos: [Equipamento]) -> Exercicio {
        Exercicio(id: id, nome: nome, musculosPrimarios: primarios, musculosSecundarios: [],
                  equipamentos: equipamentos, nivel: .iniciante, execucao: [], dicas: [],
                  errosComuns: [], respiracao: "", animacao: Animacao(duracao: 2, quadros: [QuadroAnimacao(t: 0)]))
    }

    func testBuscaIgnoraAcentosEMaiusculas() {
        let catalogo = Catalogo(exercicios: [
            exemplo(id: "supino-retto", nome: "Supino Reto", primarios: [.peito], equipamentos: [.barra]),
            exemplo(id: "rosca-direta", nome: "Rosca Direta", primarios: [.biceps], equipamentos: [.halter]),
            exemplo(id: "agachamento-livre", nome: "Agachamento Livre", primarios: [.quadriceps], equipamentos: [.barra]),
        ])
        XCTAssertEqual(catalogo.buscar(texto: "supino").map(\.id), ["supino-retto"])
        XCTAssertEqual(catalogo.buscar(texto: "ROSCA DIRETA").map(\.id), ["rosca-direta"])
        XCTAssertEqual(catalogo.buscar(texto: "agachamento").map(\.id), ["agachamento-livre"])
    }

    func testFiltrosCombinamComE() {
        let catalogo = Catalogo(exercicios: [
            exemplo(id: "a", nome: "A", primarios: [.peito], equipamentos: [.barra]),
            exemplo(id: "b", nome: "B", primarios: [.costas], equipamentos: [.barra]),
            exemplo(id: "c", nome: "C", primarios: [.costas], equipamentos: [.halter]),
        ])
        XCTAssertEqual(catalogo.buscar(grupo: .costas).map(\.id), ["b", "c"])
        XCTAssertEqual(catalogo.buscar(grupo: .costas, equipamento: .halter).map(\.id), ["c"])
        XCTAssertEqual(catalogo.buscar(texto: "", equipamento: .barra).map(\.id), ["a", "b"])
    }

    /// Acha Dados/exercicios subindo a partir deste arquivo de teste.
    private func pastaExercicios() throws -> URL {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<8 {
            url = url.deletingLastPathComponent()
            let pasta = url.appendingPathComponent("Dados/exercicios")
            if FileManager.default.fileExists(atPath: pasta.path) { return pasta }
        }
        throw XCTSkip("pasta Dados/exercicios não encontrada")
    }

    func testCarregarAgachamentoLivreReal() throws {
        let catalogo = try Catalogo.carregar(pasta: pastaExercicios())
        let exercicio = try XCTUnwrap(catalogo.exercicio(id: "agachamento-livre"))
        XCTAssertEqual(exercicio.nome, "Agachamento livre")
        XCTAssertEqual(exercicio.animacao?.validar(), [])
        XCTAssertEqual(catalogo.buscar(texto: "agachamento livre").map(\.id), ["agachamento-livre"])
    }
}