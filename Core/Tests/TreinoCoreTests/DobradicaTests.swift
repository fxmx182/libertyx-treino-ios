import XCTest
@testable import TreinoCore

/// Dobradica de quadril: soma na raiz e nas coxas, inclina o tronco pelo
/// quadril com a coluna reta e as pernas no lugar.
final class DobradicaTests: XCTestCase {
    /// Corpo com coxas um pouco flexionadas; duracao 4 (em 2s = metade, s = 0.5).
    private func animacao(dobradica: Double?) -> Animacao {
        Animacao(duracao: 4, ancora: .livre, quadros: [
            QuadroAnimacao(t: 0, articulacoes: [.coxaE: Angulos(20), .joelhoE: Angulos(30)]),
            QuadroAnimacao(t: 1, articulacoes: [.coxaE: Angulos(20), .joelhoE: Angulos(30)], dobradica: dobradica),
        ])
    }

    func testSomaNaRaizENasCoxas() {
        // em 2s: f = 0.5, s = 0.5 -> dobradica 60 vira 30 na raiz e nas coxas.
        let pose = animacao(dobradica: 60).pose(em: 2)
        XCTAssertEqual(pose.raizRotacao.flexao, 30, accuracy: 1e-9)
        XCTAssertEqual(pose.angulos[.coxaE]?.flexao ?? -1, 20 + 30, accuracy: 1e-9)
        XCTAssertEqual(pose.angulos[.coxaD]?.flexao ?? -1, 20 + 30, accuracy: 1e-9)
        // Ausente = 0: raiz e coxas ficam como estavam.
        let sem = animacao(dobradica: nil).pose(em: 2)
        XCTAssertEqual(sem.raizRotacao.flexao, 0, accuracy: 1e-9)
        XCTAssertEqual(sem.angulos[.coxaE]?.flexao ?? -1, 20, accuracy: 1e-9)
    }

    func testPernasFicamNoLugar() {
        // As DIRECOES da perna (coxa e canela) nao mudam: o giro da raiz (+f)
        // cancela o da coxa (-f). As pernas apontam para o mesmo lugar.
        let sem = animacao(dobradica: nil).posicoes(em: 2)
        let com = animacao(dobradica: 60).posicoes(em: 2)
        XCTAssertEqual(direcao(com[.joelhoE]!, com[.coxaE]!, sem[.joelhoE]!, sem[.coxaE]!), 0, accuracy: 1e-9)
        XCTAssertEqual(direcao(com[.tornozeloE]!, com[.joelhoE]!, sem[.tornozeloE]!, sem[.joelhoE]!), 0, accuracy: 1e-9)
    }

    func testTroncoInclinaComColunaReta() {
        // O peito avanca com a dobradica, mas a dobradica NAO entra na coluna nem
        // no peito (so na raiz e nas coxas): a coluna fica reta.
        let sem = animacao(dobradica: nil).posicoes(em: 2)
        let com = animacao(dobradica: 60).posicoes(em: 2)
        XCTAssertTrue(com[.peito]!.distancia(ate: sem[.peito]!) > 0.05)
        let pose = animacao(dobradica: 60).pose(em: 2)
        XCTAssertEqual(pose.angulosDe(.coluna).flexao, 0, accuracy: 1e-9)
        XCTAssertEqual(pose.angulosDe(.peito).flexao, 0, accuracy: 1e-9)
    }

    /// Distancia entre a direcao normalizada (com vs sem dobradica) de um segmento.
    private func direcao(_ aFim: Vetor3, _ aIni: Vetor3, _ bFim: Vetor3, _ bIni: Vetor3) -> Double {
        let u = normalizado(aFim - aIni)
        let v = normalizado(bFim - bIni)
        return sqrt((u.x - v.x) * (u.x - v.x) + (u.y - v.y) * (u.y - v.y) + (u.z - v.z) * (u.z - v.z))
    }

    private func normalizado(_ v: Vetor3) -> Vetor3 {
        let c = v.comprimento
        return c > 1e-9 ? Vetor3(v.x / c, v.y / c, v.z / c) : .zero
    }
}