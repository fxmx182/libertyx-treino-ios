import XCTest
@testable import TreinoCore

/// Exercício antigo (com animação) e novo (sem animação) decodificando com os
/// padrões: 3 séries, "10–12", `.forca`.
final class ExercicioPadroesTests: XCTestCase {
    private let semNovosCampos = """
    {"id": "prancha", "nome": "Prancha", "musculosPrimarios": ["abdomen"],
     "musculosSecundarios": [], "equipamentos": ["pesoCorporal"], "nivel": "iniciante",
     "execucao": [], "dicas": [], "errosComuns": [], "respiracao": ""}
    """

    func testExercicioNovoSemAnimacaoUsaOsPadroes() throws {
        let exercicio = try JSONDecoder().decode(Exercicio.self, from: Data(semNovosCampos.utf8))
        XCTAssertNil(exercicio.animacao)
        XCTAssertEqual(exercicio.seriesPadrao, 3)
        XCTAssertEqual(exercicio.repeticoes, "10–12")
        XCTAssertEqual(exercicio.tipo, .forca)
    }

    func testExercicioDeTempoComOsCamposNoJSON() throws {
        let json = """
        {"id": "prancha", "nome": "Prancha", "musculosPrimarios": ["abdomen"],
         "musculosSecundarios": [], "equipamentos": ["pesoCorporal"], "nivel": "iniciante",
         "execucao": [], "dicas": [], "errosComuns": [], "respiracao": "",
         "seriesPadrao": 4, "repeticoes": "30–45 s", "tipo": "tempo"}
        """
        let exercicio = try JSONDecoder().decode(Exercicio.self, from: Data(json.utf8))
        XCTAssertNil(exercicio.animacao)
        XCTAssertEqual(exercicio.seriesPadrao, 4)
        XCTAssertEqual(exercicio.repeticoes, "30–45 s")
        XCTAssertEqual(exercicio.tipo, .tempo)
        XCTAssertEqual(exercicio.tipo.nome, "Tempo")
        XCTAssertEqual(TipoDeExercicio.forca.nome, "Força")
    }

    func testCodificarEDecodificarComESemAnimacao() throws {
        var exercicio = try JSONDecoder().decode(Exercicio.self, from: Data(semNovosCampos.utf8))
        exercicio.animacao = Animacao(duracao: 2, quadros: [QuadroAnimacao(t: 0), QuadroAnimacao(t: 1)])
        let volta = try JSONDecoder().decode(Exercicio.self, from: JSONEncoder().encode(exercicio))
        XCTAssertEqual(volta, exercicio)

        let semAnimacao = try JSONDecoder().decode(Exercicio.self, from: Data(semNovosCampos.utf8))
        XCTAssertEqual(try JSONDecoder().decode(Exercicio.self, from: JSONEncoder().encode(semAnimacao)), semAnimacao)
    }

    /// Os arquivos do catálogo (antigos) ganham os padrões sem mudar nada.
    func testArquivosAntigosGanhamOsPadroes() throws {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<8 {
            url = url.deletingLastPathComponent()
            let pasta = url.appendingPathComponent("Dados/exercicios")
            if FileManager.default.fileExists(atPath: pasta.path) {
                let dados = try Data(contentsOf: pasta.appendingPathComponent("supino-reto.json"))
                let exercicio = try JSONDecoder().decode(Exercicio.self, from: dados)
                XCTAssertNotNil(exercicio.animacao, "os arquivos antigos continuam com animacao")
                // A tarefa 010b passou a trazer os campos no proprio JSON.
                XCTAssertEqual(exercicio.seriesPadrao, 4)
                XCTAssertEqual(exercicio.repeticoes, "8–12")
                XCTAssertEqual(exercicio.tipo, .forca)
                return
            }
        }
        throw XCTSkip("pasta Dados/exercicios não encontrada")
    }
}