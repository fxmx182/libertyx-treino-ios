import XCTest
@testable import TreinoCore

/// Os 8 arquivos do catalogo precisam decodificar e validar sem problemas.
/// (O nome do arquivo e uma sobra desta tarefa: o sandbox bloqueou rm/mv.)
final class ArquivosExerciciosTests: XCTestCase {
    private func pastaExercicios() throws -> URL {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<8 {
            url = url.deletingLastPathComponent()
            let pasta = url.appendingPathComponent("Dados/exercicios")
            if FileManager.default.fileExists(atPath: pasta.path) { return pasta }
        }
        throw XCTSkip("pasta Dados/exercicios não encontrada")
    }

    func testTodosOsArquivosValidam() throws {
        let nomes = ["barra-fixa", "supino-reto", "desenvolvimento-halteres",
                     "levantamento-terra", "agachamento-livre",
                     "remada-curvada", "rosca-direta", "elevacao-lateral"]
        let pasta = try pastaExercicios()
        for nome in nomes {
            let dados = try Data(contentsOf: pasta.appendingPathComponent("\(nome).json"))
            let exercicio = try JSONDecoder().decode(Exercicio.self, from: dados)
            XCTAssertEqual(exercicio.id, nome, "id de \(nome).json nao confere")
            let animacao = try XCTUnwrap(exercicio.animacao, "\(nome) precisa de animação")
            XCTAssertGreaterThanOrEqual(animacao.quadros.count, 2, "\(nome) precisa de 2 quadros")
            XCTAssertEqual(animacao.validar(), [], "\(nome) tem problemas de validacao")
        }
    }
}