import XCTest
@testable import TreinoCore

/// Conferências do catálogo completo: tamanho, campos preenchidos dentro dos
/// limites pedidos na tarefa e mínimo de exercícios por grupo muscular.
final class CatalogoCompletoTests: XCTestCase {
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

    /// Lista todos os arquivos com problema de uma vez, em vez de parar no primeiro.
    func testTodosOsArquivosDecodificam() throws {
        var problemas: [String] = []
        for arquivo in try FileManager.default.contentsOfDirectory(at: try pasta(), includingPropertiesForKeys: nil) {
            let id = arquivo.deletingPathExtension().lastPathComponent
            do {
                let dados = try Data(contentsOf: arquivo)
                let exercicio = try JSONDecoder().decode(Exercicio.self, from: dados)
                if exercicio.id != id { problemas.append("\(id).json: id é \"\(exercicio.id)\"") }
            } catch {
                problemas.append("\(id).json: \(error.localizedDescription)")
            }
        }
        XCTAssertEqual(problemas, [], "arquivos inválidos:\n" + problemas.joined(separator: "\n"))
    }

    func testTodosTemVideoComIdValido() throws {
        let semVideo = try catalogo().exercicios
            .filter { !Exercicio.idDeVideoValido($0.video ?? "") }.map(\.id)
        XCTAssertEqual(semVideo, [])
    }

    func testCatalogoTemPeloMenos110Exercicios() throws {
        XCTAssertGreaterThanOrEqual(try catalogo().exercicios.count, 110)
    }

    func testIdsUnicosEIguaisAosNomesDeArquivo() throws {
        let exercicios = try catalogo().exercicios
        XCTAssertEqual(Set(exercicios.map { $0.id }).count, exercicios.count, "ids repetidos")
        for exercicio in exercicios {
            XCTAssertTrue(exercicio.id.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" },
                          "\(exercicio.id) não é kebab-case")
        }
    }

    func testTextosPreenchidosDentroDosLimites() throws {
        for exercicio in try catalogo().exercicios {
            XCTAssertFalse(exercicio.nome.isEmpty)
            XCTAssertFalse(exercicio.respiracao.isEmpty, "\(exercicio.id) sem respiração")
            XCTAssertTrue(exercicio.respiracao.hasSuffix("."),
                          "\(exercicio.id): respiração é uma frase")
            XCTAssert((3...5).contains(exercicio.execucao.count),
                          "\(exercicio.id): \(exercicio.execucao.count) passos, esperado 3 a 5")
            XCTAssert((2...3).contains(exercicio.dicas.count),
                          "\(exercicio.id): \(exercicio.dicas.count) dicas, esperado 2 a 3")
            XCTAssert((2...3).contains(exercicio.errosComuns.count),
                          "\(exercicio.id): \(exercicio.errosComuns.count) erros, esperado 2 a 3")
            for texto in exercicio.execucao + exercicio.dicas + exercicio.errosComuns {
                XCTAssertFalse(texto.trimmingCharacters(in: .whitespaces).isEmpty,
                               "\(exercicio.id) tem item de texto vazio")
            }
            XCTAssertFalse(exercicio.musculosPrimarios.isEmpty)
            XCTAssertFalse(exercicio.equipamentos.isEmpty)
        }
    }

    func testSeriesPadraoEntre3E4() throws {
        for exercicio in try catalogo().exercicios {
            XCTAssert((3...4).contains(exercicio.seriesPadrao),
                          "\(exercicio.id): \(exercicio.seriesPadrao) séries")
        }
    }

    func testRepeticoesTemNumeroRealista() throws {
        for exercicio in try catalogo().exercicios {
            XCTAssert(exercicio.repeticoes.contains { $0.isNumber },
                          "\(exercicio.id): repetições \"\(exercicio.repeticoes)\" sem número")
            XCTAssertLessThanOrEqual(exercicio.repeticoes.count, 20)
            if exercicio.tipo == .tempo {
                XCTAssertTrue(exercicio.repeticoes.hasSuffix("s"),
                              "\(exercicio.id) é tempo e pede \"\(exercicio.repeticoes)\"")
            }
        }
    }

    func testNomesNaoRepetem() throws {
        let nomes = try catalogo().exercicios.map { $0.nome }
        XCTAssertEqual(Set(nomes).count, nomes.count, "nomes repetidos")
    }

    func testCadaEquipamentoApareceEmAlgumExercicio() throws {
        let usados = Set(try catalogo().exercicios.flatMap { $0.equipamentos })
        for equipamento in Equipamento.allCases {
            XCTAssertTrue(usados.contains(equipamento), "ninguém usa \(equipamento.rawValue)")
        }
    }

    func testMinimosPorGrupoMuscular() throws {
        let minimos: [GrupoMuscular: Int] = [
            .peito: 12, .costas: 12, .ombros: 10, .trapezio: 3, .biceps: 9, .triceps: 9,
            .antebraco: 3, .quadriceps: 10, .posteriores: 6, .gluteos: 7,
            .panturrilhas: 4, .lombar: 3,
        ]
        let exercicios = try catalogo().exercicios
        for (grupo, minimo) in minimos {
            let total = exercicios.filter { $0.musculosPrimarios.contains(grupo) }.count
            XCTAssertGreaterThanOrEqual(total, minimo, "\(grupo.nome): \(total), esperado \(minimo)")
        }
        // Os dois grupos que a tarefa lista somados.
        let obliquos = exercicios.filter { $0.musculosPrimarios.contains(.obliquos) }.count
        XCTAssertGreaterThanOrEqual(exercicios.filter { $0.musculosPrimarios.contains(.abdomen) }.count + obliquos, 10)
        let abdutores = exercicios.filter { $0.musculosPrimarios.contains(.abdutores) }.count
        XCTAssertGreaterThanOrEqual(exercicios.filter { $0.musculosPrimarios.contains(.adutores) }.count + abdutores, 3)
    }
}