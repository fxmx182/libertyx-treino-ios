import XCTest
@testable import TreinoCore

/// Um corpo com medidas proprias move cotovelo/punho/mao para as distancias
/// novas; o resto do corpo continua igual ao de hoje.
final class EsqueletoProporcoesTests: XCTestCase {
    private let tol = 1e-9

    /// So o braco encurta; pernas e tronco ficam como hoje.
    private let bracoCurto = Proporcoes(deslocamentos: [
        .cotoveloE: Vetor3(0, -0.20, 0), .cotoveloD: Vetor3(0, -0.20, 0),
        .punhoE: Vetor3(0, -0.18, 0), .punhoD: Vetor3(0, -0.18, 0),
        .maoE: Vetor3(0, -0.08, 0), .maoD: Vetor3(0, -0.08, 0),
    ])

    func testBracoMaisCurtoFicaNasDistanciasNovas() {
        let p = Esqueleto(proporcoes: bracoCurto).posicoes(.repouso)
        iguais(p[.ombroE]!, Vetor3(0.19, 1.44, 0))          // ombro nao muda
        iguais(p[.cotoveloE]!, Vetor3(0.19, 1.24, 0))
        iguais(p[.punhoE]!, Vetor3(0.19, 1.06, 0))
        iguais(p[.maoE]!, Vetor3(0.19, 0.98, 0))
        XCTAssertEqual(p[.cotoveloE]!.distancia(ate: p[.ombroE]!), 0.20, accuracy: tol)
        XCTAssertEqual(p[.punhoE]!.distancia(ate: p[.cotoveloE]!), 0.18, accuracy: tol)
        XCTAssertEqual(p[.maoE]!.distancia(ate: p[.punhoE]!), 0.08, accuracy: tol)
    }

    func testLadoDRepeteENaoMexeNoRestoDoCorpo() {
        let p = Esqueleto(proporcoes: bracoCurto).posicoes(.repouso)
        iguais(p[.cotoveloD]!, Vetor3(-0.19, 1.24, 0))
        XCTAssertEqual(p[.punhoD]!.distancia(ate: p[.cotoveloD]!), 0.18, accuracy: tol)
        // Tronco e pernas: continuam as medidas de hoje.
        iguais(p[.peito]!, Vetor3(0, 1.27, 0))
        iguais(p[.tornozeloE]!, Vetor3(0.09, 0.08, 0))
        iguais(p[.calcanharE]!, Vetor3(0.09, 0.0, -0.05))
    }

    func testRaizPadraoEAlturaDoQuadril() {
        XCTAssertEqual(Esqueleto.padrao.alturaQuadril, 0.95, accuracy: 1e-9)
        XCTAssertEqual(Esqueleto.padrao.raizPadrao, Vetor3(0, 0.95, 0))
        // Pernas mais curtas: a raiz desce e o pe continua no chao.
        let pernasCurtas = Proporcoes(deslocamentos: [
            .coxaE: Vetor3(0.09, -0.04, 0), .coxaD: Vetor3(-0.09, -0.04, 0),
            .joelhoE: Vetor3(0, -0.35, 0), .joelhoD: Vetor3(0, -0.35, 0),
            .tornozeloE: Vetor3(0, -0.34, 0), .tornozeloD: Vetor3(0, -0.34, 0),
            .calcanharE: Vetor3(0, -0.07, -0.04), .calcanharD: Vetor3(0, -0.07, -0.04),
            .pontaPeE: Vetor3(0, -0.07, 0.16), .pontaPeD: Vetor3(0, -0.07, 0.16),
        ])
        let esqueleto = Esqueleto(proporcoes: pernasCurtas)
        XCTAssertEqual(esqueleto.alturaQuadril, 0.80, accuracy: 1e-9)
        let p = esqueleto.posicoes(esqueleto.poseRepouso())
        XCTAssertEqual(p[.calcanharE]!.y, 0, accuracy: tol)
        XCTAssertEqual(p[.pontaPeE]!.y, 0, accuracy: tol)
    }

    private func iguais(_ obtido: Vetor3, _ esperado: Vetor3, arquivo: StaticString = #file, linha: UInt = #line) {
        XCTAssertEqual(obtido.x, esperado.x, accuracy: tol, "x", file: arquivo, line: linha)
        XCTAssertEqual(obtido.y, esperado.y, accuracy: tol, "y", file: arquivo, line: linha)
        XCTAssertEqual(obtido.z, esperado.z, accuracy: tol, "z", file: arquivo, line: linha)
    }
}