import XCTest
@testable import TreinoCore

/// Geometria exata do braco: mao no alvo, braco reto, limite de flexao,
/// lado do cotovelo e comprimentos dos elcos.
final class BracoIKTests: XCTestCase {
    private let s = Vetor3(0.19, 1.44, 0)          // ombro no mundo
    private let polo = Vetor3(1, -1, -0.3)         // cotovelo para fora/baixo/tras

    func testMaoNoAlvoAlcancavel() {
        let alvo = Vetor3(0.25, 1.30, 0.35)
        let r = BracoIK(ombro: s, alvo: alvo, polo: polo).resolver()
        XCTAssertLessThan(r.mao.distancia(ate: alvo), 0.001)
        XCTAssertEqual(r.cotovelo.distancia(ate: s), BracoIK.l1, accuracy: 1e-9)
        XCTAssertEqual(r.mao.distancia(ate: r.cotovelo), BracoIK.l2, accuracy: 1e-9)
        XCTAssertEqual(r.punho.distancia(ate: r.cotovelo), 0.26, accuracy: 1e-9)
        XCTAssertEqual(r.punho.distancia(ate: r.mao), 0.09, accuracy: 1e-9)
    }

    func testAlvoLongeBracoRetoApontandoParaEle() {
        let alvo = Vetor3(0.19, 1.44, -3)          // 3 m: fora do alcance
        let r = BracoIK(ombro: s, alvo: alvo, polo: polo).resolver()
        XCTAssertEqual(r.mao.distancia(ate: s), BracoIK.alcanceMaximo, accuracy: 1e-9)
        let paraAlvo = BracoIKTeste.normalizar(alvo - s)
        let paraMao = BracoIKTeste.normalizar(r.mao - s)
        XCTAssertEqual(paraAlvo.x * paraMao.x + paraAlvo.y * paraMao.y + paraAlvo.z * paraMao.z, 1, accuracy: 1e-9)
        // Cotovelo quase na linha ombro->mao (braco esticado).
        XCTAssertEqual(r.cotovelo.distancia(ate: s), BracoIK.l1, accuracy: 1e-9)
    }

    func testAlvoPertoDemaisFicaNoLimiteDeFlexao() {
        let r = BracoIK(ombro: s, alvo: s, polo: polo).resolver()   // alvo no ombro
        XCTAssertEqual(r.mao.distancia(ate: s), BracoIK.distanciaMinima, accuracy: 1e-9)
        XCTAssertEqual(angleEntre(r.cotovelo - s, r.mao - r.cotovelo), 160, accuracy: 0.01)
    }

    func testCotoveloFicaDoLadoDoPolo() {
        let alvo = s + Vetor3(0, -0.25, 0)
        let frente = BracoIK(ombro: s, alvo: alvo, polo: Vetor3(0, 0, 1)).resolver()
        let tras = BracoIK(ombro: s, alvo: alvo, polo: Vetor3(0, 0, -1)).resolver()
        XCTAssertGreaterThan(frente.cotovelo.z, tras.cotovelo.z)
        // Cotovelo do lado do polo tambem no plano perpendicular ao braco.
        XCTAssertGreaterThan(frente.cotovelo.z, s.z)
    }

    func testAlvoNoOmbroNaoGeraNaN() {
        let r = BracoIK(ombro: s, alvo: s, polo: Vetor3(0, 0, 1)).resolver()
        XCTAssertFalse(r.mao.x.isNaN || r.cotovelo.y.isNaN)
        XCTAssertEqual(r.mao.distancia(ate: s), BracoIK.distanciaMinima, accuracy: 1e-9)
    }

    /// Angulo (graus) entre dois vetores.
    private func angleEntre(_ a: Vetor3, _ b: Vetor3) -> Double {
        let na = BracoIKTeste.normalizar(a), nb = BracoIKTeste.normalizar(b)
        let cosseno = max(-1, min(1, na.x * nb.x + na.y * nb.y + na.z * nb.z))
        return acos(cosseno) * 180 / .pi
    }
}