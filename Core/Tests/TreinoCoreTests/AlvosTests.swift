import XCTest
@testable import TreinoCore

/// Alvos das maos: cinematica inversa. Mao no alvo (mundo/tronco), alvo
/// inalcançavel, lado do cotovelo, espelho e chave invalida.
final class AlvosTests: XCTestCase {
    /// Corpo sem alvos (ancora .pes): usado para ler a posicao dos ombros/peito.
    private func corpo() -> Animacao {
        Animacao(duracao: 2, quadros: [QuadroAnimacao(t: 0), QuadroAnimacao(t: 1)])
    }

    /// Animacao com um alvo só na maoE (espelhar preenche a maoD).
    private func comAlvo(_ alvoE: AlvoMao) -> Animacao {
        Animacao(duracao: 2, quadros: [
            QuadroAnimacao(t: 0, alvos: [.maoE: alvoE]),
            QuadroAnimacao(t: 1),
        ])
    }

    func testMaoNoAlvoMundo() {
        let ombro = corpo().posicoes(em: 0)[.ombroE]!
        let alvoE = AlvoMao(posicao: ombro + Vetor3(0, -0.5, 0))   // alcancavel (0.5 < 0.64)
        let p = comAlvo(alvoE).posicoes(em: 0)
        XCTAssertEqual(p[.maoE]!.distancia(ate: alvoE.posicao), 0, accuracy: 0.01)
        let espelho = alvoE.espelhado()
        XCTAssertEqual(p[.maoD]!.distancia(ate: espelho.posicao), 0, accuracy: 0.01)
    }

    func testMaoNoAlvoTronco() {
        // [0,0,0] no referencial do peito = a posicao do propio peito.
        let alvoE = AlvoMao(posicao: .zero, referencial: .tronco)
        let com = comAlvo(alvoE).posicoes(em: 0)
        let peito = corpo().posicoes(em: 0)[.peito]!
        XCTAssertEqual(com[.maoE]!.distancia(ate: peito), 0, accuracy: 0.01)
    }

    func testAlvoInalcancavelBracoEsticado() {
        let ombro = corpo().posicoes(em: 0)[.ombroE]!
        let alvo = ombro + Vetor3(0, -3, 0)                        // 3 m: fora do alcance
        let p = comAlvo(AlvoMao(posicao: alvo)).posicoes(em: 0)
        let braco = p[.maoE]!.distancia(ate: ombro)
        XCTAssertTrue(braco > 0.6, "braco deve esticar ~0.64 m, veio \(braco)")
        XCTAssertLessThanOrEqual(braco, 0.645)
        // Braço reto: ombro, cotovelo e mao quase colineares apontando ao alvo.
        let paraAlvo = BracoIKTeste.normalizar(alvo - ombro)
        let paraMao = BracoIKTeste.normalizar(p[.maoE]! - ombro)
        XCTAssertGreaterThan(paraAlvo.x * paraMao.x + paraAlvo.y * paraMao.y + paraAlvo.z * paraMao.z, 0.98)
    }

    func testCotoveloFicaDoLadoIndicado() {
        let ombro = corpo().posicoes(em: 0)[.ombroE]!
        let alvoE = ombro + Vetor3(0, -0.25, 0)                      // perto: braco bem dobrado
        // Cotovelo para a frente (+z) fica a frente do cotovelo do caso -z.
        let frente = comAlvo(AlvoMao(posicao: alvoE, cotovelo: Vetor3(0, 0, 1))).posicoes(em: 0)
        let tras = comAlvo(AlvoMao(posicao: alvoE, cotovelo: Vetor3(0, 0, -1))).posicoes(em: 0)
        XCTAssertGreaterThan(frente[.cotoveloE]!.z, tras[.cotoveloE]!.z)
    }

    /// Bug 2 (caso 1): ancora .pes, alvo no mundo alcancavel -> mao no alvo.
    func testCasoAuditoriaAncoraPesMaoNoAlvo() {
        let animacao = Animacao(duracao: 2, quadros: [
            QuadroAnimacao(t: 0, alvos: [.maoE: AlvoMao(posicao: Vetor3(0.25, 1.30, 0.35))]),
            QuadroAnimacao(t: 1),
        ])
        for tempo in [0.0, 0.7, 1.5] {
            let posicoes = animacao.posicoes(em: tempo)
            let alvo = Vetor3(0.25, 1.30, 0.35)
            XCTAssertLessThan(posicoes[.maoE]!.distancia(ate: alvo), 0.001, "t=\(tempo)")
        }
    }

    /// Bug 2 (caso 2): dobradica 40 + alvo no tronco alcancavel -> mao no alvo.
    func testCasoAuditoriaDobradicaAlvoNoTronco() {
        let alvo = AlvoMao(posicao: Vetor3(0.42, 0.17, -0.08), referencial: .tronco)
        let animacao = Animacao(duracao: 2, quadros: [
            QuadroAnimacao(t: 0, articulacoes: [.coxaE: Angulos(5)], dobradica: 40, alvos: [.maoE: alvo]),
            QuadroAnimacao(t: 1),
        ])
        let posicoes = animacao.posicoes(em: 0)
        let rPeito = Esqueleto.padrao.rotacoes(animacao.pose(em: 0))[.peito]!
        let esperado = posicoes[.peito]! + rPeito(alvo.posicao)
        XCTAssertLessThan(posicoes[.maoE]!.distancia(ate: esperado), 0.001)
    }

    /// Bug 2 (caso 3): alvo que pede braco esticado -> braco estende de verdade.
    func testCasoAuditoriaBracoEstende() {
        let ombro = corpo().posicoes(em: 0)[.ombroE]!
        let longe = ombro + Vetor3(0.1, -0.90, 0.05)      // pede braco reto
        let perto = ombro + Vetor3(0.1, -0.20, 0.05)      // pede flexao alta
        let animacao = Animacao(duracao: 2, quadros: [
            QuadroAnimacao(t: 0, alvos: [.maoE: AlvoMao(posicao: longe)]),
            QuadroAnimacao(t: 1),
        ])
        let reto = animacao.posicoes(em: 0)
        XCTAssertEqual(reto[.maoE]!.distancia(ate: ombro), BracoIK.alcanceMaximo, accuracy: 1e-6)
        let dobrado = Animacao(duracao: 2, quadros: [
            QuadroAnimacao(t: 0, alvos: [.maoE: AlvoMao(posicao: perto)]),
            QuadroAnimacao(t: 1),
        ]).posicoes(em: 0)
        XCTAssertLessThan(dobrado[.maoE]!.distancia(ate: perto), 0.001)
        XCTAssertGreaterThan(dobrado[.maoE]!.distancia(ate: ombro), 0.12)
    }

    func testChaveInvalidaEmAlvosFalha() {
        let json = """
        {"duracao": 2, "quadros": [{"t": 0, "alvos": {"cotoveloE": {"posicao": [0, 0, 0]}}}]}
        """.data(using: .utf8)!
        XCTAssertThrowsError(try JSONDecoder().decode(Animacao.self, from: json))
    }

    func testEDeterministico() {
        let a = comAlvo(AlvoMao(posicao: Vetor3(0.2, 0.3, 0.1))).posicoes(em: 1.3)
        let b = comAlvo(AlvoMao(posicao: Vetor3(0.2, 0.3, 0.1))).posicoes(em: 1.3)
        XCTAssertEqual(a[.maoE], b[.maoE])
    }
}

/// Pequeno helper de normalizacao para os testes (Vetor3 nao tem comprimento normalizado).
enum BracoIKTeste {
    static func normalizar(_ v: Vetor3) -> Vetor3 {
        let c = v.comprimento
        return c > 1e-9 ? Vetor3(v.x / c, v.y / c, v.z / c) : .zero
    }
}