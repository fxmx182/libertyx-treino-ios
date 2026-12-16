import XCTest
@testable import TreinoCore

/// Testes dos SINAIS dos angulos (tarefa 002, secao 4): cada frase da
/// secao 4 vira um teste, partindo do repouso com um unico angulo mudado.
/// Tolerancia de 0.001 m.
final class EsqueletoSinaisTests: XCTestCase {
    private let tol = 0.001
    private let esqueleto = Esqueleto.padrao

    private func assertIgual(_ ponto: Ponto, _ esperado: Vetor3, pose: Pose) {
        let obtido = esqueleto.posicoes(pose)[ponto]!
        XCTAssertEqual(obtido.x, esperado.x, accuracy: tol)
        XCTAssertEqual(obtido.y, esperado.y, accuracy: tol)
        XCTAssertEqual(obtido.z, esperado.z, accuracy: tol)
    }

    // MARK: - Raiz (quadril)

    func testRaizFlexaoMais90TombaParaFrente() {
        let pose = Pose(raizRotacao: Angulos(90))
        // Corpo inteiro tomba: cabeca vai para +Z.
        let p = esqueleto.posicoes(pose)
        XCTAssertGreaterThan(p[.cabeca]!.z, 0.5)
        XCTAssertLessThan(p[.cabeca]!.y, 1.2)
    }

    func testRaizFlexaoMenos90DeitadoDeCostas() {
        let pose = Pose(raizRotacao: Angulos(-90))
        let p = esqueleto.posicoes(pose)
        XCTAssertLessThan(p[.cabeca]!.z, -0.5)
        // Corpo deitado: o tronco fica ao longo de Z, na altura da raiz.
        XCTAssertEqual(p[.cabeca]!.y, p[.quadril]!.y + 0.02, accuracy: tol)
        // Os pes saem do chao (rosto/ponta para cima em relacao ao tronco).
        XCTAssertGreaterThan(p[.pontaPeE]!.y, 0.1)
    }

    func testRaizAbducaoInclinaParaEsquerda() {
        let pose = Pose(raizRotacao: Angulos(0, 90))
        let p = esqueleto.posicoes(pose)
        XCTAssertGreaterThan(p[.cabeca]!.x, 0.5)
    }

    func testRaizRotacaoViraParaEsquerda() {
        // Rostro aponta para +X. Usamos ombroE/cabeca: o giro em Y move o
        // eixo do tronco (Z) para +X.
        let pose = Pose(raizRotacao: Angulos(0, 0, 90))
        let p = esqueleto.posicoes(pose)
        // A cabeca (offset z=0.02 do pescoco) gira para +X.
        XCTAssertGreaterThan(p[.cabeca]!.x, p[.quadril]!.x)
    }

    // MARK: - Tronco (coluna/peito/pescoco)

    func testColunaFlexaoInclinaParaFrente() {
        let pose = Pose(angulos: [.coluna: Angulos(90)])
        let p = esqueleto.posicoes(pose)
        XCTAssertGreaterThan(p[.cabeca]!.z, 0.3)
        XCTAssertLessThan(p[.cabeca]!.y, 1.6)
    }

    func testColunaAbducaoInclinaParaEsquerda() {
        let pose = Pose(angulos: [.coluna: Angulos(0, 90)])
        let p = esqueleto.posicoes(pose)
        XCTAssertGreaterThan(p[.cabeca]!.x, 0.3)
    }

    func testColunaRotacaoGiraParaEsquerda() {
        let pose = Pose(angulos: [.coluna: Angulos(0, 0, 90)])
        let p = esqueleto.posicoes(pose)
        // O pescoco/cabeca (offsets em Z) giram para +X.
        XCTAssertGreaterThan(p[.cabeca]!.x, p[.coluna]!.x)
    }

    // MARK: - Braco

    func testOmbroFlexaoMais90BracoParaFrenteNaAlturaDoOmbro() {
        let pose = Pose(angulos: [.ombroE: Angulos(90)])
        let p = esqueleto.posicoes(pose)
        // Braço reto para a frente, na altura do ombro: cotovelo em +Z.
        XCTAssertEqual(p[.cotoveloE]!.z, 0.29, accuracy: tol)
        XCTAssertEqual(p[.cotoveloE]!.y, p[.ombroE]!.y, accuracy: tol)
        XCTAssertEqual(p[.punhoE]!.z, 0.55, accuracy: tol)
    }

    func testOmbroFlexaoMais180BracoParaCima() {
        let pose = Pose(angulos: [.ombroE: Angulos(180)])
        let p = esqueleto.posicoes(pose)
        XCTAssertEqual(p[.cotoveloE]!.y, p[.ombroE]!.y + 0.29, accuracy: tol)
        XCTAssertEqual(p[.cotoveloE]!.z, 0, accuracy: tol)
    }

    func testOmbroFlexaoMenosBracoParatras() {
        let pose = Pose(angulos: [.ombroE: Angulos(-90)])
        let p = esqueleto.posicoes(pose)
        XCTAssertEqual(p[.cotoveloE]!.z, -0.29, accuracy: tol)
        XCTAssertEqual(p[.cotoveloE]!.y, p[.ombroE]!.y, accuracy: tol)
    }

    func testOmbroAbducaoMais90BracoParaOLado() {
        // E em +X, D em -X, na altura do ombro.
        let poseE = Pose(angulos: [.ombroE: Angulos(0, 90)])
        let pE = esqueleto.posicoes(poseE)
        XCTAssertEqual(pE[.cotoveloE]!.x, 0.19 + 0.29, accuracy: tol)
        XCTAssertEqual(pE[.cotoveloE]!.y, pE[.ombroE]!.y, accuracy: tol)

        let poseD = Pose(angulos: [.ombroD: Angulos(0, 90)])
        let pD = esqueleto.posicoes(poseD)
        XCTAssertEqual(pD[.cotoveloD]!.x, -0.19 - 0.29, accuracy: tol)
    }

    func testCotoveloFlexaoMais90AntebracoParaFrente() {
        let pose = Pose(angulos: [.cotoveloE: Angulos(90)])
        let p = esqueleto.posicoes(pose)
        // Punho na altura do cotovelo, em +Z.
        XCTAssertEqual(p[.punhoE]!.z, 0.26, accuracy: tol)
        XCTAssertEqual(p[.punhoE]!.y, p[.cotoveloE]!.y, accuracy: tol)
    }

    func testPunhoFlexaoMaoParaFrente() {
        let pose = Pose(angulos: [.punhoE: Angulos(90)])
        let p = esqueleto.posicoes(pose)
        XCTAssertEqual(p[.maoE]!.z, 0.09, accuracy: tol)
        XCTAssertEqual(p[.maoE]!.y, p[.punhoE]!.y, accuracy: tol)
    }

    func testOmbroRotacaoExternaMaoParaFora() {
        // Com cotovelo a 90 (antebraco para a frente), rotacao externa move
        // a mao para fora: E em +X, D em -X.
        let poseE = Pose(angulos: [.ombroE: Angulos(0, 0, 90), .cotoveloE: Angulos(90)])
        let pE = esqueleto.posicoes(poseE)
        XCTAssertGreaterThan(pE[.maoE]!.x, pE[.cotoveloE]!.x + 0.1)

        let poseD = Pose(angulos: [.ombroD: Angulos(0, 0, 90), .cotoveloD: Angulos(90)])
        let pD = esqueleto.posicoes(poseD)
        XCTAssertLessThan(pD[.maoD]!.x, pD[.cotoveloD]!.x - 0.1)
    }

    // MARK: - Perna

    func testCoxaFlexaoMais90JoelhoNaAlturaDoQuadrilParaFrente() {
        let pose = Pose(angulos: [.coxaE: Angulos(90)])
        let p = esqueleto.posicoes(pose)
        XCTAssertEqual(p[.joelhoE]!.z, 0.42, accuracy: tol)
        XCTAssertEqual(p[.joelhoE]!.y, p[.coxaE]!.y, accuracy: tol)
    }

    func testCoxaFlexaoMenosPernaParatras() {
        let pose = Pose(angulos: [.coxaE: Angulos(-90)])
        let p = esqueleto.posicoes(pose)
        XCTAssertEqual(p[.joelhoE]!.z, -0.42, accuracy: tol)
    }

    func testCoxaAbducaoPernaParaOLadoDeFora() {
        let poseE = Pose(angulos: [.coxaE: Angulos(0, 90)])
        let pE = esqueleto.posicoes(poseE)
        XCTAssertEqual(pE[.joelhoE]!.x, 0.09 + 0.42, accuracy: tol)

        let poseD = Pose(angulos: [.coxaD: Angulos(0, 90)])
        let pD = esqueleto.posicoes(poseD)
        XCTAssertEqual(pD[.joelhoD]!.x, -0.09 - 0.42, accuracy: tol)
    }

    func testCoxaRotacaoExternaPontaParaFora() {
        // Rotacao externa: ponta do pé gira para fora (E em +X, D em -X).
        let poseE = Pose(angulos: [.coxaE: Angulos(0, 0, 90)])
        let pE = esqueleto.posicoes(poseE)
        XCTAssertGreaterThan(pE[.pontaPeE]!.x, pE[.tornozeloE]!.x)

        let poseD = Pose(angulos: [.coxaD: Angulos(0, 0, 90)])
        let pD = esqueleto.posicoes(poseD)
        XCTAssertLessThan(pD[.pontaPeD]!.x, pD[.tornozeloD]!.x)
    }

    func testJoelhoFlexaoMais90CanelaParatras() {
        let pose = Pose(angulos: [.joelhoE: Angulos(90)])
        let p = esqueleto.posicoes(pose)
        // Tornozelo em -Z em relacao ao joelho, mesma altura.
        XCTAssertEqual(p[.tornozeloE]!.z, p[.joelhoE]!.z - 0.40, accuracy: tol)
        XCTAssertEqual(p[.tornozeloE]!.y, p[.joelhoE]!.y, accuracy: tol)
    }

    func testTornozeloFlexaoPontaSo() {
        // Dorsiflexao: ponta do pé sobe.
        let pose = Pose(angulos: [.tornozeloE: Angulos(60)])
        let p = esqueleto.posicoes(pose)
        XCTAssertGreaterThan(p[.pontaPeE]!.y, 0.15)
    }
}