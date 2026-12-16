import XCTest
@testable import TreinoCore

final class AnimacaoTests: XCTestCase {
    /// Duas poses: em pé (t=0) e joelho dobrado 100 (t=1), duracao 4s.
    private func animacaoSimples() -> Animacao {
        Animacao(duracao: 4, quadros: [
            QuadroAnimacao(t: 0),
            QuadroAnimacao(t: 1, articulacoes: [.coxaE: Angulos(80), .joelhoE: Angulos(100)]),
        ])
    }

    func testInterpolacaoComSuavizacao() {
        let pose = animacaoSimples().pose(em: 2)
        // u = 0.5 -> s = 0.5*0.5*(3-1) = 0.5: metade do caminho.
        XCTAssertEqual(pose.angulos[.joelhoE]?.flexao ?? -1, 50, accuracy: 1e-9)
        XCTAssertEqual(pose.angulos[.coxaE]?.flexao ?? -1, 40, accuracy: 1e-9)
    }

    func testLoopEtempoNegativo() {
        let animacao = animacaoSimples()
        let em3 = animacao.pose(em: 3)
        XCTAssertEqual(animacao.pose(em: -1), em3)          // -1 == 3 no loop
        XCTAssertEqual(animacao.pose(em: 7), animacao.pose(em: 3))
        XCTAssertEqual(animacao.pose(em: 4), animacao.pose(em: 0))
    }

    func testEspelharCopiaEparaD() {
        let pose = animacaoSimples().pose(em: 2)
        XCTAssertEqual(pose.angulos[.joelhoD]?.flexao ?? -1, 50, accuracy: 1e-9)
        // Sem espelhar, o D continua ausente.
        let semEspelho = Animacao(duracao: 4, espelhar: false, quadros: [
            QuadroAnimacao(t: 0),
            QuadroAnimacao(t: 1, articulacoes: [.joelhoE: Angulos(100)]),
        ])
        XCTAssertNil(semEspelho.pose(em: 2).angulos[.joelhoD])
    }

    func testChaveDesconhecidaFalha() {
        let json = """
        {"duracao": 4, "quadros": [{"t": 0, "articulacoes": {"joelhE": [10]}}]}
        """.data(using: .utf8)!
        XCTAssertThrowsError(try JSONDecoder().decode(Animacao.self, from: json))
    }

    func testChaveQuadrilFalha() {
        let json = """
        {"duracao": 4, "quadros": [{"t": 0, "articulacoes": {"quadril": [10]}}]}
        """.data(using: .utf8)!
        XCTAssertThrowsError(try JSONDecoder().decode(Animacao.self, from: json))
    }

    func testAncoraPesNoChaoEPesCentrados() {
        let posicoes = animacaoSimples().posicoes(em: 0)
        let pes: [Ponto] = [.calcanharE, .calcanharD, .pontaPeE, .pontaPeD]
        XCTAssertEqual(posicoes[pes[0]]!.y, 0, accuracy: 1e-9)
        XCTAssertTrue(pes.allSatisfy { posicoes[$0]!.y >= -1e-9 })
        let meioCalcanhar = (posicoes[.calcanharE]! + posicoes[.calcanharD]!) * 0.5
        XCTAssertEqual(meioCalcanhar.x, 0, accuracy: 1e-9)
        XCTAssertEqual(meioCalcanhar.z, -0.05, accuracy: 1e-9)
    }

    func testAncoraMaosNaPosicaoAncora() {
        let animacao = Animacao(duracao: 4, ancora: .maos, posicaoAncora: Vetor3(0, 2.1, 0), quadros: [
            QuadroAnimacao(t: 0, articulacoes: [.ombroE: Angulos(170), .cotoveloE: Angulos(0)]),
            QuadroAnimacao(t: 1),
        ])
        let posicoes = animacao.posicoes(em: 0)
        let meio = (posicoes[.maoE]! + posicoes[.maoD]!) * 0.5
        XCTAssertEqual(meio, Vetor3(0, 2.1, 0))
    }

    func testCodificaERegravando() throws {
        let original = animacaoSimples()
        let dados = try JSONEncoder().encode(original)
        XCTAssertEqual(try JSONDecoder().decode(Animacao.self, from: dados), original)
    }
}