import XCTest
@testable import TreinoCore

/// O descanso: conta pelo relógio, pode ser pulado e ajustado (+15, −15, até zerar).
final class SessaoDeExercicioDescansoTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 2_000)

    private func emDescanso(total: Int = 3, descanso: TimeInterval = 60) -> SessaoDeExercicio {
        var sessao = SessaoDeExercicio(exercicioID: "remada-curvada", totalDeSeries: total, descanso: descanso)
        sessao.concluirSerie(repeticoes: 10, em: t0)
        return sessao
    }

    func testRestanteContaParaBaixo() {
        let sessao = emDescanso()
        XCTAssertEqual(sessao.restanteDoDescanso(em: t0.addingTimeInterval(20)), 40, accuracy: 1e-9)
        XCTAssertEqual(sessao.fimDoDescanso, t0.addingTimeInterval(60))
    }

    func testRestanteNuncaNegativo() {
        let sessao = emDescanso()
        XCTAssertEqual(sessao.restanteDoDescanso(em: t0.addingTimeInterval(300)), 0, accuracy: 1e-9)
    }

    func testRestanteZeroForaDoDescanso() {
        let nova = SessaoDeExercicio(exercicioID: "remada-curvada", totalDeSeries: 3, descanso: 60)
        XCTAssertEqual(nova.restanteDoDescanso(em: t0), 0, accuracy: 1e-9)

        var realizado = SessaoDeExercicio(exercicioID: "remada-curvada", totalDeSeries: 1, descanso: 60)
        realizado.concluirSerie(repeticoes: 10, em: t0)
        XCTAssertEqual(realizado.restanteDoDescanso(em: t0), 0, accuracy: 1e-9)
    }

    func testAtualizarTerminaPeloRelogioMesmoEmSegundoPlano() {
        var sessao = emDescanso()
        sessao.atualizar(em: t0.addingTimeInterval(10))
        XCTAssertEqual(sessao.fase, .descansando)

        // Voltou 30 min depois: o descanso já acabou, sem tique no meio.
        sessao.atualizar(em: t0.addingTimeInterval(1_800))
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertEqual(sessao.serieAtual, 2)
    }

    func testAtualizarNaoMexeForaDoDescanso() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.atualizar(em: t0.addingTimeInterval(500))
        XCTAssertEqual(sessao.fase, .emSerie)

        var realizado = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 1, descanso: 60)
        realizado.concluirSerie(repeticoes: 10, em: t0)
        realizado.atualizar(em: t0.addingTimeInterval(500))
        XCTAssertEqual(realizado.fase, .realizado)
        XCTAssertEqual(realizado.fim, t0)
    }

    func testPularVoltaParaEmSerie() {
        var sessao = emDescanso()
        sessao.pularDescanso(em: t0.addingTimeInterval(3))
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertEqual(sessao.restanteDoDescanso(em: t0.addingTimeInterval(3)), 0, accuracy: 1e-9)

        sessao.pularDescanso(em: t0.addingTimeInterval(4))  // ja estava em serie
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertEqual(sessao.series.count, 1)
    }

    func testAjustarMaisQuinze() {
        var sessao = emDescanso()
        sessao.ajustarDescanso(segundos: 15, em: t0)
        XCTAssertEqual(sessao.fase, .descansando)
        XCTAssertEqual(sessao.fimDoDescanso, t0.addingTimeInterval(75))
        XCTAssertEqual(sessao.restanteDoDescanso(em: t0), 75, accuracy: 1e-9)
    }

    func testAjustarMenosQuinze() {
        var sessao = emDescanso()
        sessao.ajustarDescanso(segundos: -15, em: t0)
        XCTAssertEqual(sessao.fase, .descansando)
        XCTAssertEqual(sessao.fimDoDescanso, t0.addingTimeInterval(45))
    }

    func testAjustarAteZerarVoltaParaEmSerie() {
        var sessao = emDescanso()
        sessao.ajustarDescanso(segundos: -60, em: t0)
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.fimDoDescanso)

        var outro = emDescanso()
        outro.ajustarDescanso(segundos: -500, em: t0)  // passa do zero
        XCTAssertEqual(outro.fase, .emSerie)
        XCTAssertNil(outro.fimDoDescanso)
    }

    func testAjustarNoFimExatoDoDescansoTermina() {
        var sessao = emDescanso()
        sessao.ajustarDescanso(segundos: -45, em: t0)
        XCTAssertEqual(sessao.fase, .descansando)
        sessao.ajustarDescanso(segundos: -15, em: t0)  // faltava 45, chega a 0
        XCTAssertEqual(sessao.fase, .emSerie)
    }

    func testAjustarNadaForaDoDescanso() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.ajustarDescanso(segundos: 15, em: t0)
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.fimDoDescanso)
    }
}