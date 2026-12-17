import XCTest
@testable import TreinoCore

/// "Fazer mais uma série" na tela de realizado: soma 1 no total e volta para
/// `.emSerie`, mantendo as séries feitas e o `inicio` (o tempo total continua).
final class SessaoDeExercicioMaisUmaSerieTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 5_000)

    private func realizado(total: Int = 3) -> SessaoDeExercicio {
        var sessao = SessaoDeExercicio(exercicioID: "rosca-direta", totalDeSeries: total, descanso: 60)
        for numero in 1...total {
            let agora = t0.addingTimeInterval(TimeInterval(numero))
            sessao.concluirSerie(repeticoes: 10, peso: 20, em: agora)
            // Pula o descanso para poder concluir a serie seguinte (na ultima,
            // a sessao ja esta em `.realizado` e o pulo nao faz nada).
            sessao.pularDescanso(em: agora)
        }
        return sessao
    }

    func testDepoisDaUltimaSerieEstaRealizado() {
        let sessao = realizado()
        XCTAssertEqual(sessao.fase, .realizado)
        XCTAssertEqual(sessao.series.count, 3)
        XCTAssertEqual(sessao.totalDeSeries, 3)
        XCTAssertEqual(sessao.fim, t0.addingTimeInterval(3))
        XCTAssertTrue(sessao.podeMaisUmaSerie)
    }

    func testFazerMaisUmaSerieVoltaParaEmSerie() {
        var sessao = realizado()
        sessao.fazerMaisUmaSerie(em: t0.addingTimeInterval(4))
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertEqual(sessao.totalDeSeries, 4)
        XCTAssertEqual(sessao.series.count, 3, "as series feitas continuam")
        XCTAssertEqual(sessao.serieAtual, 4)
        // O `inicio` e o toque da 1ª serie: t0 + 1 s (o helper comeca em t0 + 1).
        XCTAssertEqual(sessao.inicio, t0.addingTimeInterval(1), "o tempo total continua contando do comeco")
        XCTAssertNil(sessao.fim)
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertFalse(sessao.exercicioTerminado)
    }

    func testNovaSerieFechaODescansoDepois() {
        // A serie extra sempre e a ultima do novo total; com o total subido
        // para 5 ela deixa descanso no meio.
        var sessao = realizado()
        sessao.fazerMaisUmaSerie(em: t0.addingTimeInterval(4))
        XCTAssertEqual(sessao.totalDeSeries, 4)
        sessao.mudarTotalDeSeries(5, em: t0.addingTimeInterval(5))
        sessao.concluirSerie(repeticoes: 12, peso: 20, em: t0.addingTimeInterval(6))
        XCTAssertEqual(sessao.fase, .descansando)
        XCTAssertEqual(sessao.series.count, 4)
        XCTAssertEqual(sessao.fimDoDescanso, t0.addingTimeInterval(66))
    }

    func testNovaSerieUltimaEncerraODescanso() {
        // Sem subir o total, a serie extra e a ultima: termina sem descanso.
        var sessao = realizado()
        sessao.fazerMaisUmaSerie(em: t0.addingTimeInterval(4))
        sessao.concluirSerie(repeticoes: 12, peso: 20, em: t0.addingTimeInterval(5))
        XCTAssertEqual(sessao.fase, .realizado)
        XCTAssertEqual(sessao.series.count, 4)
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertEqual(sessao.totalDeSeries, 4)
    }

    func testSoFuncionaNoRealizado() {
        var emCurso = SessaoDeExercicio(exercicioID: "rosca-direta", totalDeSeries: 3, descanso: 60)
        emCurso.fazerMaisUmaSerie(em: t0)
        XCTAssertEqual(emCurso.totalDeSeries, 3, "em serie nao muda o total")
        XCTAssertEqual(emCurso.fase, .emSerie)

        var descansando = SessaoDeExercicio(exercicioID: "rosca-direta", totalDeSeries: 3, descanso: 60)
        descansando.concluirSerie(repeticoes: 10, em: t0)
        XCTAssertEqual(descansando.fase, .descansando)
        descansando.fazerMaisUmaSerie(em: t0.addingTimeInterval(1))
        XCTAssertEqual(descansando.totalDeSeries, 3, "no descanso nao muda o total")
        XCTAssertEqual(descansando.fase, .descansando)
    }

    func testNaoPassaDoLimiteDeVinte() {
        var sessao = realizado(total: 20)
        XCTAssertFalse(sessao.podeMaisUmaSerie)
        sessao.fazerMaisUmaSerie(em: t0.addingTimeInterval(1))
        XCTAssertEqual(sessao.totalDeSeries, 20)
        XCTAssertEqual(sessao.fase, .realizado)
    }

    func testGuardaODescansoNovoNoCodificado() throws {
        var sessao = realizado(total: 2)
        sessao.fazerMaisUmaSerie(em: t0.addingTimeInterval(3))
        let dados = try JSONEncoder().encode(sessao)
        let volta = try JSONDecoder().decode(SessaoDeExercicio.self, from: dados)
        XCTAssertEqual(volta, sessao)
    }
}