import XCTest
@testable import TreinoCore

/// `Proporcoes.padrao` (vazio) tem de dar exatamente as posicoes de antes, e os
/// dois arquivos do Blender (mulher e homem) precisam carregar e validar.
final class ProporcoesTests: XCTestCase {
    private let tol = 1e-9

    func testPadraoVazioDaAsMesmasPosicoesDeAntes() {
        XCTAssertTrue(Proporcoes.padrao.deslocamentos.isEmpty)
        let p = Esqueleto.padrao.posicoes(.repouso)
        iguais(p[.quadril]!, Vetor3(0, 0.95, 0))
        iguais(p[.peito]!, Vetor3(0, 1.27, 0))
        iguais(p[.cabeca]!, Vetor3(0, 1.60, 0.02))
        iguais(p[.ombroE]!, Vetor3(0.19, 1.44, 0))
        iguais(p[.cotoveloE]!, Vetor3(0.19, 1.15, 0))
        iguais(p[.punhoE]!, Vetor3(0.19, 0.89, 0))
        iguais(p[.maoE]!, Vetor3(0.19, 0.80, 0))
        iguais(p[.tornozeloE]!, Vetor3(0.09, 0.08, 0))
        iguais(p[.calcanharE]!, Vetor3(0.09, 0.0, -0.05))
        iguais(p[.pontaPeE]!, Vetor3(0.09, 0.0, 0.17))
        // Um Esqueleto criado sem proporcoes e o mesmo que o padrao.
        XCTAssertEqual(Esqueleto(proporcoes: .padrao).posicoes(.repouso), p)
        XCTAssertEqual(Esqueleto.padrao.raizPadrao.y, 0.95, accuracy: tol)
    }

    private func iguais(_ obtido: Vetor3, _ esperado: Vetor3, arquivo: StaticString = #file, linha: UInt = #line) {
        XCTAssertEqual(obtido.x, esperado.x, accuracy: tol, "x", file: arquivo, line: linha)
        XCTAssertEqual(obtido.y, esperado.y, accuracy: tol, "y", file: arquivo, line: linha)
        XCTAssertEqual(obtido.z, esperado.z, accuracy: tol, "z", file: arquivo, line: linha)
    }

    func testCaiNoDeslocamentoDeHojeQuandoFaltaAPonto() {
        let corpo = Proporcoes(deslocamentos: [.cotoveloE: Vetor3(0, -0.20, 0)])
        XCTAssertEqual(corpo.deslocamento(.cotoveloE).y, -0.20, accuracy: tol)
        XCTAssertEqual(corpo.deslocamento(.cotoveloD), Ponto.cotoveloD.deslocamento)
        XCTAssertEqual(corpo.deslocamento(.coxaE), Ponto.coxaE.deslocamento)
    }

    // MARK: - Os arquivos do Blender

    /// Sobe as pastas ate achar `Dados/avatar` (os testes rodam fora da raiz).
    private func pastaAvatar() throws -> URL {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<8 {
            url = url.deletingLastPathComponent()
            let pasta = url.appendingPathComponent("Dados/avatar")
            if FileManager.default.fileExists(atPath: pasta.path) { return pasta }
        }
        throw XCTSkip("pasta Dados/avatar não encontrada")
    }

    /// As 4 medidas que a tarefa 007d alinha nos humanos, com o valor do
    /// Esqueleto padrao (0,29 / 0,26 / 0,42 / 0,40). Cada deslocamento do JSON
    /// vai do pai para o filho, entao o comprimento dele ja e a medida.
    private let medidas: [(ponto: Ponto, nome: String, alvo: Double)] = [
        (.cotoveloE, "ombro->cotovelo", 0.29),
        (.punhoE, "cotovelo->punho", 0.26),
        (.joelhoE, "coxa->joelho", 0.42),
        (.tornozeloE, "joelho->tornozelo", 0.40),
    ]

    func testCarregaOsDoisCorpos() throws {
        let pasta = try pastaAvatar()
        for sexo in ["mulher", "homem"] {
            let corpo = try Proporcoes.carregar(url: pasta.appendingPathComponent("proporcoes-\(sexo).json"))
            XCTAssertEqual(corpo.corpo, sexo)
            XCTAssertEqual(corpo.deslocamentos.count, Ponto.allCases.count, "\(sexo): faltou ponto")
            for item in medidas {
                let medida = corpo.deslocamento(item.ponto).comprimento
                XCTAssertEqual(medida, item.alvo, accuracy: 0.001,
                               "\(sexo): \(item.nome) fora da medida do Core")
            }
        }
    }

    /// Os 8 exercicios validam no corpo de hoje e nos dois medidos.
    /// (O mesmo que `ferramentas/quadros.sh` confere, sem subir container.)
    func testOsOitoExerciciosValidamNosTresCorpos() throws {
        let pasta = try pastaAvatar()
        let exercicios = pasta.deletingLastPathComponent().appendingPathComponent("exercicios")
        let nomes = ["barra-fixa", "supino-reto", "desenvolvimento-halteres",
                     "levantamento-terra", "agachamento-livre",
                     "remada-curvada", "rosca-direta", "elevacao-lateral"]
        for nome in nomes {
            let dados = try Data(contentsOf: exercicios.appendingPathComponent("\(nome).json"))
            let exercicio = try JSONDecoder().decode(Exercicio.self, from: dados)
            let animacao = try XCTUnwrap(exercicio.animacao, "\(nome) precisa de animação")
            for sexo in ["padrao", "mulher", "homem"] {
                let corpo = sexo == "padrao" ? Proporcoes.padrao
                    : try Proporcoes.carregar(url: pasta.appendingPathComponent("proporcoes-\(sexo).json"))
                XCTAssertEqual(animacao.validar(esqueleto: Esqueleto(proporcoes: corpo)), [],
                               "\(nome)/\(sexo) tem problemas")
            }
        }
    }
}