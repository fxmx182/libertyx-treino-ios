import XCTest
@testable import TreinoCore

/// Tarefa 007e: num corpo QUE NAO e o padrao, os bracos com alvo COPIAM o
/// movimento aprovado (mesmas direcoes angulares, comprimentos do corpo).
/// Com o padrao, nada muda (a maos ficam no alvo, como antes).
final class AnimacaoCorpoTests: XCTestCase {
    private let tol = 0.5  // graus, tolerancia da tarefa

    /// Animacao curta com alvo em maoE (espelhar = true gera o maoD).
    private let animacao = Animacao(
        duracao: 2.0, ancora: .pes,
        quadros: [
            QuadroAnimacao(t: 0.0, alvos: [.maoE: AlvoMao(posicao: Vetor3(0.4, 1.0, 0.1))]),
            QuadroAnimacao(t: 0.5, alvos: [.maoE: AlvoMao(posicao: Vetor3(0.3, 1.1, 0.05))]),
        ])

    /// Corpo com o tronco 5 cm mais curto (coluna 0,12 -> 0,07).
    private let corpoCurto = Esqueleto(proporcoes: Proporcoes(
        corpo: "teste", deslocamentos: [.coluna: Vetor3(0, 0.07, 0)]))

    /// Angulo ombro-cotovelo-punho (graus) nas posicoes dadas.
    private func anguloDoCotovelo(_ p: [Ponto: Vetor3], ladoE: Bool) -> Double {
        let ombro = p[ladoE ? .ombroE : .ombroD]!
        let cotovelo = p[ladoE ? .cotoveloE : .cotoveloD]!
        let punho = p[ladoE ? .punhoE : .punhoD]!
        let a = ombro - cotovelo
        let b = punho - cotovelo
        let cosseno = (a.x * b.x + a.y * b.y + a.z * b.z) / (a.comprimento * b.comprimento)
        return acos(min(max(cosseno, -1), 1)) * 180 / .pi
    }

    func testAnguloDoCotoveloIgualAoDoPadrao() {
        for tempo in [0.25, 0.75, 1.25, 1.75] {
            let padrao = animacao.posicoes(em: tempo, esqueleto: .padrao)
            let corpo = animacao.posicoes(em: tempo, esqueleto: corpoCurto)
            XCTAssertEqual(anguloDoCotovelo(corpo, ladoE: true),
                           anguloDoCotovelo(padrao, ladoE: true),
                           accuracy: tol, "tempo \(tempo) (lado E)")
            XCTAssertEqual(anguloDoCotovelo(corpo, ladoE: false),
                           anguloDoCotovelo(padrao, ladoE: false),
                           accuracy: tol, "tempo \(tempo) (lado D)")
        }
    }

    /// Com o padrao o braço continua por IK: a mao fica no alvo do instante.
    func testPadraoNadaMuda() throws {
        for tempo in [0.25, 1.25] {
            let p = animacao.posicoes(em: tempo)  // sem argumentos = padrao
            let corpo = animacao.posicoes(em: tempo, esqueleto: .padrao)
            XCTAssertEqual(p, corpo)
            // Alvo de maoE interpolado no instante (espelhado no D).
            let t = animacao.trecho(em: tempo)
            let s = t.u * t.u * (3 - 2 * t.u)
            let alvoA = try XCTUnwrap(t.a.alvos?[.maoE]).posicao
            let alvoB = try XCTUnwrap(t.b.alvos?[.maoE]).posicao
            let alvoE = alvoA + (alvoB - alvoA) * s
            XCTAssertEqual(p[.maoE]!.distancia(ate: alvoE), 0, accuracy: 1e-6,
                           "tempo \(tempo)")
        }
    }
}