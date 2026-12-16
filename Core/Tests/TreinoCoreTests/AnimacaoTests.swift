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

    /// Bug do loop: depois do ultimo quadro a pose volta ao primeiro.
    /// Quadros t=0 (joelho 0) e t=0.5 (joelho 100), duracao 2: em t=1.5 (f=0.75)
    /// o trecho e de 0.5 a 1, metade do caminho de volta -> joelho 50.
    func testUltimoQuadroInterpolaDeVoltaAoPrimeiro() {
        let animacao = Animacao(duracao: 2, quadros: [
            QuadroAnimacao(t: 0),
            QuadroAnimacao(t: 0.5, articulacoes: [.joelhoE: Angulos(100)]),
        ])
        let alvos = Animacao(duracao: 2, quadros: [
            QuadroAnimacao(t: 0, alvos: [.maoE: AlvoMao(posicao: Vetor3(0, 1, 0))]),
            QuadroAnimacao(t: 0.5, alvos: [.maoE: AlvoMao(posicao: Vetor3(0, 2, 0))]),
        ])
        XCTAssertEqual(animacao.pose(em: 1.5).angulos[.joelhoE]?.flexao ?? -1, 50, accuracy: 1e-9)
        // Nos alvos vale a mesma regra: o trecho e de 0.5 ate 1, voltando a 0.
        let trecho = alvos.trecho(em: 1.5)
        XCTAssertEqual(trecho.a.t, 0.5)
        XCTAssertEqual(trecho.b.t, 0)
        XCTAssertEqual(trecho.u, 0.5, accuracy: 1e-9)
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