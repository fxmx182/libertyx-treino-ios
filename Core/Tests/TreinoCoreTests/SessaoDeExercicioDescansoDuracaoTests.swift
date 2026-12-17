import XCTest
@testable import TreinoCore

/// O descanso em curso sabe quando começou e quanto dura (o anel usa isso), e a
/// sessão sai do `.realizado` para fazer uma série a mais.
final class SessaoDeExercicioDescansoDuracaoTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 3_000)

    private func emDescanso(total: Int = 4, descanso: TimeInterval = 60) -> SessaoDeExercicio {
        var sessao = SessaoDeExercicio(exercicioID: "supino-reto", totalDeSeries: total, descanso: descanso)
        sessao.concluirSerie(repeticoes: 10, em: t0)
        return sessao
    }

    func testDescansoGuardaQuandoComecou() {
        let sessao = emDescanso()
        XCTAssertEqual(sessao.inicioDoDescanso, t0)
        XCTAssertEqual(sessao.fimDoDescanso, t0.addingTimeInterval(60))
        XCTAssertEqual(sessao.duracaoDoDescanso ?? -1, 60, accuracy: 1e-9)
    }

    func testForaDoDescansoNaoTemInicioNemDuracao() {
        let nova = SessaoDeExercicio(exercicioID: "supino-reto", totalDeSeries: 3, descanso: 60)
        XCTAssertNil(nova.inicioDoDescanso)
        XCTAssertNil(nova.duracaoDoDescanso)

        var realizado = SessaoDeExercicio(exercicioID: "supino-reto", totalDeSeries: 1, descanso: 60)
        realizado.concluirSerie(repeticoes: 10, em: t0)
        XCTAssertNil(realizado.inicioDoDescanso, "na ultima serie nao tem descanso")
        XCTAssertNil(realizado.duracaoDoDescanso)
    }

    func testMaisQuinzeAumentaADuracaoDoDescanso() {
        var sessao = emDescanso()
        sessao.ajustarDescanso(segundos: 15, em: t0)
        XCTAssertEqual(sessao.inicioDoDescanso, t0, "o inicio fica onde estava")
        XCTAssertEqual(sessao.fimDoDescanso, t0.addingTimeInterval(75))
        XCTAssertEqual(sessao.duracaoDoDescanso ?? -1, 75, accuracy: 1e-9)
        XCTAssertEqual(sessao.restanteDoDescanso(em: t0), 75, accuracy: 1e-9)
    }

    func testMenosQuinzeDiminuiADuracaoDoDescanso() {
        var sessao = emDescanso()
        sessao.ajustarDescanso(segundos: -15, em: t0)
        XCTAssertEqual(sessao.duracaoDoDescanso ?? -1, 45, accuracy: 1e-9)
    }

    func testTerminarODescansoLimpaInicioEDuracao() {
        var sessao = emDescanso()
        sessao.atualizar(em: t0.addingTimeInterval(60))
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.inicioDoDescanso)
        XCTAssertNil(sessao.duracaoDoDescanso)

        var pulado = emDescanso()
        pulado.pularDescanso(em: t0.addingTimeInterval(2))
        XCTAssertNil(pulado.inicioDoDescanso)
        XCTAssertNil(pulado.duracaoDoDescanso)

        var zerado = emDescanso()
        zerado.ajustarDescanso(segundos: -60, em: t0)
        XCTAssertNil(zerado.inicioDoDescanso)
        XCTAssertNil(zerado.duracaoDoDescanso)
    }

    func testDesfazerUltimaSerieLimpaODescanso() {
        var sessao = emDescanso()
        sessao.desfazerUltimaSerie(em: t0.addingTimeInterval(1))
        XCTAssertEqual(sessao.fase, .emSerie)
        XCTAssertNil(sessao.inicioDoDescanso)
        XCTAssertNil(sessao.duracaoDoDescanso)
    }
}