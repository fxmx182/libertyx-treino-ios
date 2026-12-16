import XCTest
@testable import TreinoCore

final class AnimacaoValidacaoTests: XCTestCase {
    private func animacaoComQuadros(_ quadros: [QuadroAnimacao], ancora: Ancora = .pes,
                                   posicaoAncora: Vetor3? = nil) -> Animacao {
        Animacao(duracao: 4, ancora: ancora, posicaoAncora: posicaoAncora, quadros: quadros)
    }

    func testDuracaoInvalida() {
        let problemas = Animacao(duracao: 0, quadros: [QuadroAnimacao(t: 0)]).validar()
        XCTAssertEqual(problemas.count, 1)
        XCTAssertTrue(problemas[0].contains("duracao"))
    }

    func testNenhumQuadro() {
        XCTAssertEqual(animacaoComQuadros([]).validar(), ["nenhum quadro"])
    }

    func testTempoForaDaOrdemERepetido() {
        let problemas = animacaoComQuadros([
            QuadroAnimacao(t: 0),
            QuadroAnimacao(t: 0.5, articulacoes: [.joelhoE: Angulos(50)]),
            QuadroAnimacao(t: 0.4),
            QuadroAnimacao(t: 1),
        ]).validar()
        XCTAssertTrue(problemas.contains { $0.contains("fora de ordem") })
    }

    func testTempoRepetido() {
        let problemas = animacaoComQuadros([
            QuadroAnimacao(t: 0),
            QuadroAnimacao(t: 0.5, articulacoes: [.joelhoE: Angulos(50)]),
            QuadroAnimacao(t: 0.5),
            QuadroAnimacao(t: 1),
        ]).validar()
        XCTAssertTrue(problemas.contains { $0.contains("repetido") })
    }

    func testPrimeiroQuadroTemQueSerZero() {
        let problemas = animacaoComQuadros([
            QuadroAnimacao(t: 0.5, articulacoes: [.joelhoE: Angulos(50)]),
            QuadroAnimacao(t: 1),
        ]).validar()
        XCTAssertTrue(problemas.contains { $0.contains("primeiro quadro") })
    }

    func testAncoraMaosSemPosicao() {
        let problemas = animacaoComQuadros([QuadroAnimacao(t: 0)], ancora: .maos).validar()
        XCTAssertTrue(problemas.contains { $0.contains("posicaoAncora") })
    }

    func testAnguloForaDoLimite() {
        let problemas = animacaoComQuadros([
            QuadroAnimacao(t: 0),
            QuadroAnimacao(t: 0.5, articulacoes: [.joelhoE: Angulos(170)]),
            QuadroAnimacao(t: 1),
        ]).validar()
        XCTAssertTrue(problemas.contains("t=0.5: joelhoE flexão 170 fora de 0...150"))
    }

    func testAngulosDentroDosLimitesNaoGeramProblema() {
        let problemas = animacaoComQuadros([
            QuadroAnimacao(t: 0),
            QuadroAnimacao(t: 0.5, articulacoes: [
                .coxaE: Angulos(80), .joelhoE: Angulos(100),
                .coluna: Angulos(20), .ombroE: Angulos(-40), .cotoveloE: Angulos(120),
            ]),
            QuadroAnimacao(t: 1),
        ]).validar()
        XCTAssertTrue(problemas.isEmpty)
    }

    func testPontoAbaixoDoChao() {
        // Braços esticados para cima; a âncora baixa faz os pés furarem o chão.
        let animacao = Animacao(duracao: 4, ancora: .maos, posicaoAncora: Vetor3(0, 2.0, 0), quadros: [
            QuadroAnimacao(t: 0, articulacoes: [.ombroE: Angulos(180), .cotoveloE: Angulos(0)]),
            QuadroAnimacao(t: 1),
        ])
        let problemas = animacao.validar()
        XCTAssertTrue(problemas.contains { $0.contains("abaixo do chão") }, "\(problemas)")
    }

    func testAnimacaoPerfeitaNaoTemProblemas() {
        let posicao = Vetor3(0, 2.1, 0)
        let animacao = animacaoComQuadros([
            QuadroAnimacao(t: 0),
            QuadroAnimacao(t: 1, articulacoes: [.coxaE: Angulos(10), .joelhoE: Angulos(10)]),
        ], ancora: .maos, posicaoAncora: posicao)
        XCTAssertTrue(animacao.validar().isEmpty)
    }
}