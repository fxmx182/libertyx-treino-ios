import Foundation
import XCTest
@testable import TreinoCore

/// Testes de invariancia e codificacao do esqueleto (tarefa 002, secao 6):
/// comprimento dos segmentos, espelhamento E/D com angulos, decodificacao JSON.
final class EsqueletoInvarianciaTests: XCTestCase {
    private let tol = 0.001
    private let esqueleto = Esqueleto.padrao

    // MARK: - Comprimento dos segmentos e invariante

    func testComprimentoDosSegmentosNaoMudaEmNenhumaPose() {
        let poses = [
            Pose.repouso,
            Pose(angulos: [.ombroE: Angulos(120, 30, -45), .cotoveloE: Angulos(80),
                           .coluna: Angulos(20, -10, 15), .coxaE: Angulos(-40, 25, -30),
                           .joelhoE: Angulos(70), .tornozeloE: Angulos(-20)]),
            Pose(raizPosicao: Vetor3(0.3, 1.0, -0.2), raizRotacao: Angulos(45, 10, 90),
                 angulos: [.punhoD: Angulos(60), .coxaD: Angulos(-90, 0, 45),
                           .joelhoD: Angulos(100), .peito: Angulos(0, 0, -30)]),
            Pose(angulos: [.quadril: Angulos(30), .coluna: Angulos(10),
                           .ombroD: Angulos(170, -20, 0), .coxaE: Angulos(5)]),
        ]
        for (pai, filho) in Esqueleto.segmentos {
            let esperado = esqueleto.posicoes(.repouso)[pai]!.distancia(
                ate: esqueleto.posicoes(.repouso)[filho]!)
            XCTAssertGreaterThan(esperado, 0)
            for pose in poses {
                let p = esqueleto.posicoes(pose)
                XCTAssertEqual(p[pai]!.distancia(ate: p[filho]!), esperado, accuracy: tol,
                               "segmento \(pai) -> \(filho) mudou de comprimento")
            }
        }
    }

    func testPosicoesContemTodosOsPontos() {
        let p = esqueleto.posicoes(Pose.repouso)
        XCTAssertEqual(Set(p.keys), Set(Ponto.allCases))
    }

    func testSegmentosSaoTodosOsPontosComPai() {
        XCTAssertEqual(Esqueleto.segmentos.count, Ponto.allCases.count - 1)
        for ponto in Ponto.allCases {
            guard let pai = ponto.pai else { continue }
            XCTAssertTrue(Esqueleto.segmentos.contains(where: { $0.0 == pai && $0.1 == ponto }))
        }
    }

    // MARK: - Lado D espelha o lado E com angulos iguais

    func testLadoDEspelhaLadoEComAngulosIguais() {
        let pares: [(Ponto, Ponto)] = [
            (.ombroE, .ombroD), (.cotoveloE, .cotoveloD), (.punhoE, .punhoD),
            (.coxaE, .coxaD), (.joelhoE, .joelhoD), (.tornozeloE, .tornozeloD),
        ]
        var angulos: [Ponto: Angulos] = [:]
        for (e, d) in pares {
            angulos[e] = Angulos(35, 20, 10)
            angulos[d] = Angulos(35, 20, 10)
        }
        angulos[.punhoE] = Angulos(-40)
        angulos[.punhoD] = Angulos(-40)
        let p = esqueleto.posicoes(Pose(angulos: angulos))
        for (e, d) in pares {
            XCTAssertEqual(p[e]!.x, -p[d]!.x, accuracy: tol)
            XCTAssertEqual(p[e]!.y, p[d]!.y, accuracy: tol)
            XCTAssertEqual(p[e]!.z, p[d]!.z, accuracy: tol)
        }
        XCTAssertEqual(p[.maoE]!.x, -p[.maoD]!.x, accuracy: tol)
        XCTAssertEqual(p[.maoE]!.y, p[.maoD]!.y, accuracy: tol)
        XCTAssertEqual(p[.maoE]!.z, p[.maoD]!.z, accuracy: tol)
    }

    // MARK: - Codificacao JSON

    func testAngulosDecodificaDeArraysDeTamanhoVariavel() {
        let decoder = JSONDecoder()
        let um = try! decoder.decode(Angulos.self, from: Data("[30]".utf8))
        XCTAssertEqual(um, Angulos(30))
        let dois = try! decoder.decode(Angulos.self, from: Data("[30, 10]".utf8))
        XCTAssertEqual(dois, Angulos(30, 10))
        let tres = try! decoder.decode(Angulos.self, from: Data("[30, 10, 5]".utf8))
        XCTAssertEqual(tres, Angulos(30, 10, 5))
    }

    func testVetor3DecodificaDeArray() {
        let v = try! JSONDecoder().decode(Vetor3.self, from: Data("[1, 2, 3]".utf8))
        XCTAssertEqual(v, Vetor3(1, 2, 3))
        XCTAssertEqual(v.comprimento, (1 + 4 + 9).squareRoot(), accuracy: tol)
    }
}