import XCTest
@testable import TreinoCore

/// O IK com os comprimentos de um corpo medido: alcanca o alvo, respeita o
/// limite de flexao e o alcance maximo DESSES comprimentos.
final class BracoIKProporcoesTests: XCTestCase {
    private let ombro = Vetor3(0.19, 1.44, 0)
    private let polo = Vetor3(1, -1, -0.3)
    /// Braco do corpo medido: L1 = 0.24, antebraço 0.18, mao 0.13.
    private let curtos = ComprimentosBraco(l1: 0.24, l2: 0.31, fracaoPunho: 0.18 / 0.31)

    func testAlcancaAlvoAlcancavelComOsComprimentosNovos() {
        let alvo = ombro + Vetor3(0, -0.40, 0)
        let r = BracoIK(ombro: ombro, alvo: alvo, polo: polo, comprimentos: curtos).resolver()
        XCTAssertEqual(r.mao.distancia(ate: alvo), 0, accuracy: 1e-9)
        XCTAssertEqual(r.cotovelo.distancia(ate: ombro), 0.24, accuracy: 1e-9)
        XCTAssertEqual(r.mao.distancia(ate: r.cotovelo), 0.31, accuracy: 1e-9)
        XCTAssertEqual(r.punho.distancia(ate: r.cotovelo), 0.18, accuracy: 1e-9)
    }

    func testLimiteDeFlexaoEAlcanceVemDosComprimentosNovos() {
        let perto = BracoIK(ombro: ombro, alvo: ombro, polo: polo, comprimentos: curtos).resolver()
        XCTAssertEqual(perto.mao.distancia(ate: ombro), curtos.distanciaMinima, accuracy: 1e-9)
        XCTAssertLessThan(curtos.distanciaMinima, BracoIK.distanciaMinima)  // braco curto, dobra menos

        let longe = BracoIK(ombro: ombro, alvo: ombro + Vetor3(0, -3, 0), polo: polo, comprimentos: curtos).resolver()
        XCTAssertEqual(longe.mao.distancia(ate: ombro), curtos.alcanceMaximo, accuracy: 1e-9)
        XCTAssertLessThan(curtos.alcanceMaximo, BracoIK.alcanceMaximo)
    }

    /// Sem comprimentos proprios, o IK continua com os valores de hoje.
    func testSemComprimentosValeODiaDeHoje() {
        let alvo = ombro + Vetor3(0, -0.40, 0)
        let r = BracoIK(ombro: ombro, alvo: alvo, polo: polo).resolver()
        XCTAssertEqual(r.cotovelo.distancia(ate: ombro), BracoIK.l1, accuracy: 1e-9)
        XCTAssertEqual(r.mao.distancia(ate: r.cotovelo), BracoIK.l2, accuracy: 1e-9)
    }

    func testComprimentosDoEsqueletoPadraoRepetemOsValoresDeHoje() {
        let c = ComprimentosBraco.doEsqueleto(.padrao, ladoE: true)
        XCTAssertEqual(c.l1, BracoIK.l1, accuracy: 1e-12)
        XCTAssertEqual(c.l2, BracoIK.l2, accuracy: 1e-12)
        XCTAssertEqual(c.fracaoPunho, BracoIK.fracaoPunho, accuracy: 1e-12)
        XCTAssertEqual(c.distanciaMinima, BracoIK.distanciaMinima, accuracy: 1e-12)
        XCTAssertEqual(c.alcanceMaximo, BracoIK.alcanceMaximo, accuracy: 1e-12)
    }
}