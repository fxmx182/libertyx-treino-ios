import XCTest
@testable import TreinoCore

/// O resumo: séries, repetições somadas, volume (só com peso E repetição) e duração.
final class SessaoDeExercicioResumoTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 4_000)

    func testVolumeSoContaOndeTemPesoERepeticao() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 4, descanso: 60)
        sessao.concluirSerie(repeticoes: 10, peso: 40, em: t0)                  // 400
        sessao.pularDescanso(em: t0.addingTimeInterval(1))
        sessao.concluirSerie(repeticoes: 10, peso: nil, em: t0.addingTimeInterval(2))   // sem peso
        sessao.pularDescanso(em: t0.addingTimeInterval(3))
        sessao.concluirSerie(repeticoes: nil, peso: 40, em: t0.addingTimeInterval(4))   // sem repeticao
        sessao.pularDescanso(em: t0.addingTimeInterval(5))
        sessao.concluirSerie(repeticoes: 5, peso: 20, em: t0.addingTimeInterval(6))     // 100

        let resumo = sessao.resumo
        XCTAssertEqual(resumo.series, 4)
        XCTAssertEqual(resumo.repeticoes, 25)
        XCTAssertEqual(resumo.volume, 500, accuracy: 1e-9)
    }

    func testResumoDuranteAExecucao() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60)
        sessao.concluirSerie(repeticoes: 8, peso: 30, em: t0)
        let resumo = sessao.resumo
        XCTAssertEqual(resumo.series, 1)
        XCTAssertEqual(resumo.repeticoes, 8)
        XCTAssertEqual(resumo.volume, 240, accuracy: 1e-9)
        XCTAssertNil(resumo.duracao, "ainda nao terminou")
    }

    func testDuracaoEInicioFimDoExercicioRealizado() {
        var sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 2, descanso: 60, inicio: t0)
        sessao.concluirSerie(repeticoes: 10, em: t0.addingTimeInterval(10))
        sessao.pularDescanso(em: t0.addingTimeInterval(11))
        sessao.concluirSerie(repeticoes: 10, em: t0.addingTimeInterval(70))

        XCTAssertEqual(sessao.inicio, t0, "o toque em comecar vale como inicio")
        XCTAssertEqual(sessao.resumo.duracao ?? -1, 70, accuracy: 1e-9)
    }

    func testResumoDeSessaoVazia() {
        let resumo = SessaoDeExercicio(exercicioID: "x", totalDeSeries: 3, descanso: 60).resumo
        XCTAssertEqual(resumo.series, 0)
        XCTAssertEqual(resumo.repeticoes, 0)
        XCTAssertEqual(resumo.volume, 0, accuracy: 1e-9)
        XCTAssertNil(resumo.duracao)
    }

    func testVolumeDaSerieFeitaSoComPesoPositivo() {
        XCTAssertEqual(SerieFeita(numero: 1, repeticoes: 10, peso: 40, horario: t0).volume ?? -1, 400, accuracy: 1e-9)
        XCTAssertNil(SerieFeita(numero: 1, repeticoes: 10, horario: t0).volume)
        XCTAssertNil(SerieFeita(numero: 1, peso: 40, horario: t0).volume)
        XCTAssertNil(SerieFeita(numero: 1, repeticoes: 0, peso: 40, horario: t0).volume)
        // Peso do corpo: repeticao sem peso entra na soma de repeticoes, nao no volume.
        XCTAssertNil(SerieFeita(numero: 1, repeticoes: 30, horario: t0).volume)
    }
}