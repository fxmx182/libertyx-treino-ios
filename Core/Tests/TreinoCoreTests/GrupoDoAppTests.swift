import XCTest
@testable import TreinoCore

/// O agrupamento da tela inicial: todo exercício cai em algum cartão, os 15 cardio
/// e de corpo inteiro ficam só em "Corpo inteiro" e cada `GrupoMuscular` tem um
/// único cartão.
final class GrupoDoAppTests: XCTestCase {
    private func pasta() throws -> URL {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<8 {
            url = url.deletingLastPathComponent()
            let pasta = url.appendingPathComponent("Dados/exercicios")
            if FileManager.default.fileExists(atPath: pasta.path) { return pasta }
        }
        throw XCTSkip("pasta Dados/exercicios não encontrada")
    }

    private func catalogo() throws -> Catalogo {
        try Catalogo.carregar(pasta: try pasta())
    }

    func testTodoExercicioCaiEmUmGrupoDoApp() throws {
        var semGrupo: [String] = []
        for exercicio in try catalogo().exercicios where GrupoDoApp.grupoDo(exercicio) == nil {
            semGrupo.append(exercicio.id)
        }
        XCTAssertEqual(semGrupo, [], "exercícios sem cartão:\n" + semGrupo.joined(separator: "\n"))
    }

    func testCadaGrupoMuscularTemUmUnicoCartao() throws {
        // Nenhum músculo em dois cartões e nenhum músculo fora dos cartões.
        let todos = GrupoDoApp.allCases.flatMap { $0.gruposMusculares }
        XCTAssertEqual(Set(todos).count, todos.count, "músculo em dois cartões: \(todos)")
        XCTAssertEqual(Set(todos), Set(GrupoMuscular.allCases), "falta músculo nos cartões")
    }

    func testCorpoInteiroNaoTemGrupoMuscular() {
        XCTAssertTrue(GrupoDoApp.corpoInteiro.gruposMusculares.isEmpty)
        XCTAssertEqual(GrupoDoApp.idsDeCorpoInteiro.count, 15)
    }

    func testOsCardioFicamNoCorpoInteiro() throws {
        let exercicios = try catalogo().exercicios
        for id in GrupoDoApp.idsDeCorpoInteiro {
            let exercicio = try XCTUnwrap(exercicios.first { $0.id == id }, "falta \(id).json")
            XCTAssertEqual(GrupoDoApp.grupoDo(exercicio), .corpoInteiro, "\(id) fora do corpo inteiro")
        }
    }

    func testContagemPorGrupoSomaOCatalogoInteiro() throws {
        let catalogo = try catalogo()
        let contagem = catalogo.contagemPorGrupo()
        XCTAssertEqual(contagem.map(\.grupo), GrupoDoApp.allCases, "cartões fora de ordem")
        XCTAssertEqual(contagem.reduce(0) { $0 + $1.total }, catalogo.exercicios.count,
                       "a soma dos cartões não fecha com o catálogo")
        XCTAssertEqual(contagem.first { $0.grupo == .corpoInteiro }?.total, 15)
        for item in contagem where item.grupo != .corpoInteiro {
            XCTAssertGreaterThan(item.total, 0, "\(item.grupo.nome) ficou vazio")
        }
    }

    func testExerciciosDoCartaoNaoEntramEmOutro() throws {
        let catalogo = try catalogo()
        let dePernas = Set(catalogo.exerciciosDo(grupo: .pernas).map(\.id))
        XCTAssertFalse(dePernas.contains("burpee"), "burpee é corpo inteiro, não pernas")
        XCTAssertFalse(dePernas.contains("polichinelo"))
        let deCostas = Set(catalogo.exerciciosDo(grupo: .costas).map(\.id))
        XCTAssertFalse(deCostas.contains("corda-naval"))
        let deAbdomen = Set(catalogo.exerciciosDo(grupo: .abdomen).map(\.id))
        XCTAssertFalse(deAbdomen.contains("mountain-climber"))
        let dePosteriores = Set(catalogo.exerciciosDo(grupo: .pernas).map(\.id))
        XCTAssertFalse(dePosteriores.contains("kettlebell-swing"))
    }

    func testExerciciosDoCartaoUsamSoSeusGruposMusculares() throws {
        for grupo in GrupoDoApp.allCases where grupo != .corpoInteiro {
            for exercicio in try catalogo().exerciciosDo(grupo: grupo) {
                XCTAssertNotNil(exercicio.musculosPrimarios.first { grupo.gruposMusculares.contains($0) },
                                "\(exercicio.id) no cartão \(grupo.nome) sem músculo do cartão")
            }
        }
    }
}