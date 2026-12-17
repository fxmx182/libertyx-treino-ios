import XCTest
@testable import TreinoCore

/// Mexer no total de séries (inclusive para terminar) e desfazer a última.
final class SessaoDeExercicioSeriesTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 3_000)

    func testMudarParaCimaDuranteEmSerie() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.mudarTotalDeSeries(5, em: t0)
        XCTAssertEqual(sessao.totalDeSeries, 5)
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertEqual(sessao.serieAtual, 1)
    }

    func testMudarParaBaixoNoDescansoTerminaAExercicio() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.concluirSerie(repeticoes: 10, em: t0)
        XCTAssertEqual(sessao.fase, .descansando)

        sessao.mudarTotalDeSeries(1, em: t0.addingTimeInterval(5))
        XCTAssertEqual(sessao.totalDeSeries, 1)
        XCTAssertEqual(sessao.fase, .realizado)
        XCTAssertEqual(sessao.fim, t0.addingTimeInterval(5))
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertEqual(sessao.resumo.series, 1)
    }

    func testMudarParaBaixoEmSerieTerminaAExercicio() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 4, descanso: 60)
        sessao.concluirSerie(repeticoes: 10, em: t0)
        sessao.pularDescanso(em: t0.addingTimeInterval(1))
        sessao.concluirSerie(repeticoes: 10, em: t0.addingTimeInterval(2))
        sessao.pularDescanso(em: t0.addingTimeInterval(3))
        XCTAssertEqual(sessao.fase, .emSerie, "voltou a fazer a serie 3")

        sessao.mudarTotalDeSeries(2, em: t0.addingTimeInterval(4))
        XCTAssertEqual(sessao.totalDeSeries, 2)
        XCTAssertEqual(sessao.fase, .realizado)
        XCTAssertEqual(sessao.fim, t0.addingTimeInterval(4))
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertEqual(sessao.resumo.series, 2)
    }

    func testMudarNuncaAbaixoDasSeriesFeitas() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.concluirSerie(repeticoes: 10, em: t0)
        sessao.mudarTotalDeSeries(0, em: t0.addingTimeInterval(1))
        XCTAssertEqual(sessao.totalDeSeries, 1, "nao pode ficar menos que as series ja feitas")
        XCTAssertEqual(sessao.fase, .realizado)

        sessao.mudarTotalDeSeries(0, em: t0.addingTimeInterval(2))  // nada abaixo
        XCTAssertEqual(sessao.totalDeSeries, 1)
    }

    func testLimiteSuperiorEValorIgual() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.mudarTotalDeSeries(50, em: t0)
        XCTAssertEqual(sessao.totalDeSeries, 20)
        sessao.mudarTotalDeSeries(20, em: t0)
        XCTAssertEqual(sessao.totalDeSeries, 20)
        XCTAssertEqual(sessao.fase, .emSerie)
    }

    func testMudarEmEmSerieSoTrocaOTotal() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.concluirSerie(repeticoes: 10, em: t0)
        sessao.pularDescanso(em: t0.addingTimeInterval(1))
        sessao.mudarTotalDeSeries(2, em: t0.addingTimeInterval(2))
        XCTAssertEqual(sessao.totalDeSeries, 2)
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertEqual(sessao.serieAtual, 2, "ja fez 1 de 2")
    }

    func testDesfazerTiraUltimaSerieEVoltaParaEmSerie() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.concluirSerie(repeticoes: 10, peso: 40, em: t0)
        sessao.pularDescanso(em: t0.addingTimeInterval(61))
        sessao.concluirSerie(repeticoes: 9, peso: 40, em: t0.addingTimeInterval(70))
        XCTAssertEqual(sessao.fase, .descansando)

        sessao.desfazerUltimaSerie(em: t0.addingTimeInterval(71))
        XCTAssertEqual(sessao.series.count, 1)
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertEqual(sessao.serieAtual, 2)
        XCTAssertEqual(sessao.inicio, t0, "mantem o inicio")
    }

    func testDesfazerDeRealizadoVoltaParaEmSerie() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.concluirSerie(repeticoes: 10, em: t0)
        sessao.pularDescanso(em: t0.addingTimeInterval(1))
        sessao.concluirSerie(repeticoes: 9, em: t0.addingTimeInterval(2))
        sessao.pularDescanso(em: t0.addingTimeInterval(3))
        sessao.concluirSerie(repeticoes: 8, em: t0.addingTimeInterval(4))
        XCTAssertEqual(sessao.fase, .realizado)

        sessao.desfazerUltimaSerie(em: t0.addingTimeInterval(5))
        XCTAssertEqual(sessao.series.count, 2)
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.fim)
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertEqual(sessao.serieAtual, 3, "refaz a ultima serie")

        sessao.concluirSerie(repeticoes: 8, em: t0.addingTimeInterval(6))
        XCTAssertEqual(sessao.fase, .realizado)
    }

    func testDesfazerSemSerieNaoFazNada() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.desfazerUltimaSerie(em: t0)
        XCTAssertEqual(sessao.series, [])
        XCTAssertEqual(sessao.fase, .emSerie)
    }
}