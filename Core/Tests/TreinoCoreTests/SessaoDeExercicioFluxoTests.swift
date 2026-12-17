import XCTest
@testable import TreinoCore

/// O fluxo pedido: série → descanso → série ... → realizado, sem descanso no fim.
final class SessaoDeExercicioFluxoTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 1_000)

    private func sessao(total: Int = 3, descanso: TimeInterval = 60) -> SessaoDeExercicio {
        SessaoDeExercicio(exercicioID: "supino-reto", totalDeSeries: total, descanso: descanso)
    }

    func testNovaSessaoEstaEmSerieNaSerieUm() {
        let sessao = sessao()
        XCTAssertEqual(sessao.exercicioID, "supino-reto")
        XCTAssertEqual(sessao.totalDeSeries, 3)
        XCTAssertEqual(sessao.descansoPadrao, 60, accuracy: 1e-9)
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertEqual(sessao.series, [])
        XCTAssertEqual(sessao.serieAtual, 1)
        XCTAssertNil(sessao.fimDoDescanso)
        XCTAssertNil(sessao.inicio)
        XCTAssertNil(sessao.fim)
        XCTAssertFalse(sessao.exercicioTerminado)
    }

    func testFluxoCompletoDeTresSeries() {
        var sessao = sessao()

        sessao.concluirSerie(repeticoes: 10, peso: 40, em: t0)
        XCTAssertEqual(sessao.fase, .descansando)
        XCTAssertEqual(sessao.series.count, 1)
        XCTAssertEqual(sessao.serieAtual, 2)
        XCTAssertEqual(sessao.inicio, t0)
        XCTAssertEqual(sessao.fimDoDescanso, t0.addingTimeInterval(60))
        XCTAssertNil(sessao.fim)

        sessao.atualizar(em: t0.addingTimeInterval(60))
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.fimDoDescanso)

        sessao.concluirSerie(repeticoes: 9, peso: 40, em: t0.addingTimeInterval(61))
        XCTAssertEqual(sessao.fase, .descansando)
        XCTAssertEqual(sessao.series.count, 2)
        XCTAssertEqual(sessao.fimDoDescanso, t0.addingTimeInterval(121))

        sessao.pularDescanso(em: t0.addingTimeInterval(62))
        XCTAssertEqual(sessao.fase, .emSerie)

        sessao.concluirSerie(repeticoes: 8, peso: 40, em: t0.addingTimeInterval(63))
        XCTAssertEqual(sessao.fase, .realizado)
        XCTAssertTrue(sessao.exercicioTerminado)
        XCTAssertEqual(sessao.fim, t0.addingTimeInterval(63))
        XCTAssertNil(sessao.fimDoDescanso, "nao tem descanso depois da ultima serie")
        XCTAssertEqual(sessao.series.map(\.numero), [1, 2, 3])
        XCTAssertEqual(sessao.series.map(\.repeticoes), [10, 9, 8])
        XCTAssertEqual(sessao.resumo.duracao ?? -1, 63, accuracy: 1e-9)
    }

    func testUmaUnicaSerieTerminaSemDescanso() {
        var sessao = sessao(total: 1)
        sessao.concluirSerie(repeticoes: 12, peso: nil, em: t0)
        XCTAssertEqual(sessao.fase, .realizado)
        XCTAssertEqual(sessao.fim, t0)
        XCTAssertEqual(sessao.series.count, 1)
    }

    func testConcluirSerieSoFuncionaEmEmSerie() {
        var emCurso = sessao()
        emCurso.concluirSerie(repeticoes: 10, em: t0)
        emCurso.concluirSerie(repeticoes: 10, em: t0.addingTimeInterval(1))  // em descanso
        XCTAssertEqual(emCurso.series.count, 1, "no descanso o toque nao cria serie")
        XCTAssertEqual(emCurso.fase, .descansando)

        var jaRealizado = sessao(total: 1)
        jaRealizado.concluirSerie(repeticoes: 10, em: t0)
        jaRealizado.concluirSerie(repeticoes: 10, em: t0.addingTimeInterval(5))
        XCTAssertEqual(jaRealizado.series.count, 1)
        XCTAssertEqual(jaRealizado.fim, t0)
    }

    func testCodificarEDecodificar() throws {
        var sessao = sessao()
        sessao.concluirSerie(repeticoes: 10, peso: 40, em: t0)
        sessao.pularDescanso(em: t0.addingTimeInterval(1))

        let dados = try JSONEncoder().encode(sessao)
        let volta = try JSONDecoder().decode(SessaoDeExercicio.self, from: dados)
        XCTAssertEqual(volta, sessao)
    }
}