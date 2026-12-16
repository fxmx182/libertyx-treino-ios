import XCTest
@testable import TreinoCore

/// Testes do esqueleto do avatar (tarefa 002): repouso, sinais dos angulos,
/// simetria E/D, comprimento dos segmentos e codificacao JSON.
final class EsqueletoTests: XCTestCase {
    private let tol = 0.001
    private let raiz = Vetor3(0, 0.95, 0)
    private let esqueleto = Esqueleto.padrao

    private func posicoes(_ pose: Pose) -> [Ponto: Vetor3] {
        esqueleto.posicoes(pose)
    }

    private func assertIgual(_ ponto: Ponto, _ esperado: Vetor3, pose: Pose = .repouso) {
        let obtido = posicoes(pose)[ponto]!
        XCTAssertEqual(obtido.x, esperado.x, accuracy: tol)
        XCTAssertEqual(obtido.y, esperado.y, accuracy: tol)
        XCTAssertEqual(obtido.z, esperado.z, accuracy: tol)
    }

    // MARK: - Tabela da postura de repouso (secao 2)

    func testRepousoAlturasDoCorpoCentral() {
        let p = posicoes(.repouso)
        XCTAssertEqual(p.count, Ponto.allCases.count)
        assertIgual(.quadril, raiz)
        assertIgual(.coluna, Vetor3(0, 1.07, 0))
        assertIgual(.peito, Vetor3(0, 1.27, 0))
        assertIgual(.pescoco, Vetor3(0, 1.48, 0))
        assertIgual(.cabeca, Vetor3(0, 1.60, 0.02))
        assertIgual(.topoCabeca, Vetor3(0, 1.75, 0.02))
    }

    func testRepousoBracosCaidos() {
        assertIgual(.ombroE, Vetor3(0.19, 1.44, 0))
        assertIgual(.cotoveloE, Vetor3(0.19, 1.15, 0))
        assertIgual(.punhoE, Vetor3(0.19, 0.89, 0))
        assertIgual(.maoE, Vetor3(0.19, 0.80, 0))
        assertIgual(.ombroD, Vetor3(-0.19, 1.44, 0))
        assertIgual(.cotoveloD, Vetor3(-0.19, 1.15, 0))
        assertIgual(.punhoD, Vetor3(-0.19, 0.89, 0))
        assertIgual(.maoD, Vetor3(-0.19, 0.80, 0))
    }

    func testRepousoPeEsNoChao() {
        assertIgual(.coxaE, Vetor3(0.09, 0.90, 0))
        assertIgual(.joelhoE, Vetor3(0.09, 0.48, 0))
        assertIgual(.tornozeloE, Vetor3(0.09, 0.08, 0))
        assertIgual(.calcanharE, Vetor3(0.09, 0.0, -0.05))
        assertIgual(.pontaPeE, Vetor3(0.09, 0.0, 0.17))
        assertIgual(.coxaD, Vetor3(-0.09, 0.90, 0))
        assertIgual(.joelhoD, Vetor3(-0.09, 0.48, 0))
        assertIgual(.tornozeloD, Vetor3(-0.09, 0.08, 0))
        assertIgual(.calcanharD, Vetor3(-0.09, 0.0, -0.05))
        assertIgual(.pontaPeD, Vetor3(-0.09, 0.0, 0.17))
        XCTAssertEqual(posicoes(.repouso)[.pontaPeE]!.y, 0, accuracy: tol)
        XCTAssertEqual(posicoes(.repouso)[.pontaPeD]!.y, 0, accuracy: tol)
    }

    func testSimetriaRepousoELadoDEspelhado() {
        let pares: [(Ponto, Ponto)] = [
            (.ombroE, .ombroD), (.cotoveloE, .cotoveloD), (.punhoE, .punhoD), (.maoE, .maoD),
            (.coxaE, .coxaD), (.joelhoE, .joelhoD), (.tornozeloE, .tornozeloD),
            (.calcanharE, .calcanharD), (.pontaPeE, .pontaPeD),
        ]
        let p = posicoes(.repouso)
        for (esquerda, direita) in pares {
            let e = p[esquerda]!
            let d = p[direita]!
            XCTAssertEqual(e.x, -d.x, accuracy: tol)
            XCTAssertEqual(e.y, d.y, accuracy: tol)
            XCTAssertEqual(e.z, d.z, accuracy: tol)
        }
    }
}