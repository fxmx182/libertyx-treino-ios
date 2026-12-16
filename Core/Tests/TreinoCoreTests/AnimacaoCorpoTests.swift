import XCTest
@testable import TreinoCore

/// Tarefas 007e e 007e4: num corpo QUE NAO e o padrao, TODOS os brazos com
/// alvo copiam o movimento aprovado `D` (mesmas direcoes angulares,
/// comprimentos do corpo) — vale para alvo no TRONCO e para alvo no MUNDO.
/// Com o padrao, nada muda (as maos ficam no alvo, como antes).
final class AnimacaoCorpoTests: XCTestCase {
    private let tol = 0.5  // graus, tolerancia da tarefa

    /// Animacao curta com alvo em maoE no TRONCO (espelhar = true gera o maoD).
    private let animacaoTronco = Animacao(
        duracao: 2.0, ancora: .pes,
        quadros: [
            QuadroAnimacao(t: 0.0, alvos: [.maoE: AlvoMao(posicao: Vetor3(0.4, 1.0, 0.1),
                                                          referencial: .tronco)]),
            QuadroAnimacao(t: 0.5, alvos: [.maoE: AlvoMao(posicao: Vetor3(0.3, 1.1, 0.05),
                                                          referencial: .tronco)]),
        ])

    /// A mesma animacao, mas com alvo no MUNDO (referencial default): em um
    /// corpo em uso ele COPIA as direcoes do padrao (007e4), nao roda IK.
    private let animacaoMundo = Animacao(
        duracao: 2.0, ancora: .pes,
        quadros: [
            QuadroAnimacao(t: 0.0, alvos: [.maoE: AlvoMao(posicao: Vetor3(0.4, 1.0, 0.1))]),
            QuadroAnimacao(t: 0.5, alvos: [.maoE: AlvoMao(posicao: Vetor3(0.3, 1.1, 0.05))]),
        ])

    /// Corpo com o tronco 5 cm mais curto (coluna 0,12 -> 0,07).
    private let corpoCurto = Esqueleto(proporcoes: Proporcoes(
        corpo: "teste", deslocamentos: [.coluna: Vetor3(0, 0.07, 0)]))

    /// Corpo com a canela E longa (0,50) e a D padrao (0,40). Pernas retas:
    /// em `D` os dois pes ficam no chao; no corpo o pe E sai 0,10 acima
    /// (fora) — a perna E e corrigida com IK (canela 0,50 + coxa 0,42 =
    /// 0,92, alcancando os 0,92 ate o pe de `D`). O pe D tambem sai 0,10
    /// acima mas a perna D (0,82) nao alcanca — fica onde esta.
    private let corpoPeFora = Esqueleto(proporcoes: Proporcoes(
        corpo: "teste-pe",
        deslocamentos: [.tornozeloE: Vetor3(0, -0.50, 0), .tornozeloD: Vetor3(0, -0.40, 0)]))

    /// Animacao sem alvos: pernas retas o tempo todo, ancora .pes
    /// (os pes ancora o corpo no chao).
    private let animacaoPe = Animacao(
        duracao: 1.0, espelhar: false, ancora: .pes,
        quadros: [
            QuadroAnimacao(t: 0.0, articulacoes: [.coxaE: Angulos(0)]),
            QuadroAnimacao(t: 1.0, articulacoes: [.coxaE: Angulos(0)]),
        ])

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

    /// Alvo no TRONCO (007e): o corpo copia as direcoes do padrao.
    func testAnguloDoCotoveloIgualAoDoPadrao() {
        for tempo in [0.25, 0.75, 1.25, 1.75] {
            let padrao = animacaoTronco.posicoes(em: tempo, esqueleto: .padrao)
            let corpo = animacaoTronco.posicoes(em: tempo, esqueleto: corpoCurto)
            XCTAssertEqual(anguloDoCotovelo(corpo, ladoE: true),
                           anguloDoCotovelo(padrao, ladoE: true),
                           accuracy: tol, "tempo \(tempo) (lado E)")
            XCTAssertEqual(anguloDoCotovelo(corpo, ladoE: false),
                           anguloDoCotovelo(padrao, ladoE: false),
                           accuracy: tol, "tempo \(tempo) (lado D)")
        }
    }

    /// Alvo no MUNDO (007e4): o corpo NAO roda IK; copia as direcoes do
    /// padrao, entao o angulo do cotovelo do corpo = o do padrao (+-0,5°).
    func testAlvoNoMundoCopiaAsDirecoesDoPadrao() {
        for tempo in [0.25, 0.75, 1.25, 1.75] {
            let padrao = animacaoMundo.posicoes(em: tempo, esqueleto: .padrao)
            let corpo = animacaoMundo.posicoes(em: tempo, esqueleto: corpoCurto)
            XCTAssertEqual(anguloDoCotovelo(corpo, ladoE: true),
                           anguloDoCotovelo(padrao, ladoE: true),
                           accuracy: tol, "tempo \(tempo) (lado E)")
            XCTAssertEqual(anguloDoCotovelo(corpo, ladoE: false),
                           anguloDoCotovelo(padrao, ladoE: false),
                           accuracy: tol, "tempo \(tempo) (lado D)")
        }
    }

    /// Com o padrao o braco continua por IK: a mao fica no alvo do instante.
    func testPadraoNadaMuda() throws {
        for tempo in [0.25, 1.25] {
            let p = animacaoMundo.posicoes(em: tempo)  // sem argumentos = padrao
            let corpo = animacaoMundo.posicoes(em: tempo, esqueleto: .padrao)
            XCTAssertEqual(p, corpo)
            // Alvo de maoE interpolado no instante (espelhado no D).
            let t = animacaoMundo.trecho(em: tempo)
            let s = t.u * t.u * (3 - 2 * t.u)
            let alvoA = try XCTUnwrap(t.a.alvos?[.maoE]).posicao
            let alvoB = try XCTUnwrap(t.b.alvos?[.maoE]).posicao
            let alvoE = alvoA + (alvoB - alvoA) * s
            XCTAssertEqual(p[.maoE]!.distancia(ate: alvoE), 0, accuracy: 1e-6,
                           "tempo \(tempo)")
        }
    }

    /// Pe no chao (007e2): em `D` os pes ficam no chao; no corpo o pe E sai
    /// 0,10 acima — a perna E e corrigida com IK: o tornozelo E vai para a
    /// posicao do tornozelo de `D` (e o pe E volta ao chao, rigido com o
    /// tornozelo). O pe D tambem saiu 0,10 acima mas a perna D (0,82) nao
    /// alcanca — nao foi corrigido (fica onde a FK o deixou).
    func testPeForaVoltaParaAPosicaoDeD() throws {
        let padrao = animacaoPe.posicoes(em: 0.5, esqueleto: .padrao)
        let corpo = animacaoPe.posicoes(em: 0.5, esqueleto: corpoPeFora)
        // No corpo, o tornozelo E vai para a posicao do tornozelo de `D`.
        XCTAssertEqual(corpo[.tornozeloE]!.distancia(ate: padrao[.tornozeloE]!), 0,
                       accuracy: 1e-6)
        // O pe E volta ao chao (rigido com o tornozelo).
        XCTAssertLessThanOrEqual(corpo[.calcanharE]!.y, 0.01)
    }
}