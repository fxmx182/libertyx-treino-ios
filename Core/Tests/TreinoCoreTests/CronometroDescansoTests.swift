import XCTest
@testable import TreinoCore

final class CronometroDescansoTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 1_000)

    func testNovoEstaParadoComADuracaoInteira() {
        var cronometro = CronometroDescanso(duracao: 90)
        XCTAssertEqual(cronometro.estado, .parado)
        XCTAssertEqual(cronometro.duracao, 90, accuracy: 1e-9)
        XCTAssertEqual(cronometro.restante(em: t0), 90, accuracy: 1e-9)
        XCTAssertFalse(cronometro.terminou(em: t0))
        XCTAssertNil(cronometro.horarioDoFim())
    }

    func testIniciarComeDoZero() {
        var cronometro = CronometroDescanso(duracao: 90)
        cronometro.iniciar(em: t0)
        XCTAssertEqual(cronometro.estado, .rodando)
        XCTAssertEqual(cronometro.restante(em: t0), 90, accuracy: 1e-9)
        XCTAssertEqual(cronometro.horarioDoFim(), t0.addingTimeInterval(90))
    }

    func testIniciarDeQualquerEstadoRecomeDoZero() {
        var cronometro = CronometroDescanso(duracao: 60)
        cronometro.iniciar(em: t0)
        cronometro.pausar(em: t0.addingTimeInterval(10))
        cronometro.iniciar(em: t0.addingTimeInterval(20))
        XCTAssertEqual(cronometro.estado, .rodando)
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(20)), 60, accuracy: 1e-9)
    }

    func testRestanteContaParaBaixo() {
        var cronometro = CronometroDescanso(duracao: 90)
        cronometro.iniciar(em: t0)
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(30)), 60, accuracy: 1e-9)
        XCTAssertFalse(cronometro.terminou(em: t0.addingTimeInterval(30)))
    }

    func testRestanteNuncaFicaNegativo() {
        var cronometro = CronometroDescanso(duracao: 30)
        cronometro.iniciar(em: t0)
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(120)), 0, accuracy: 1e-9)
        XCTAssertTrue(cronometro.terminou(em: t0.addingTimeInterval(120)))
    }

    func testPausaCongelaERetomarContinua() {
        var cronometro = CronometroDescanso(duracao: 90)
        cronometro.iniciar(em: t0)
        cronometro.pausar(em: t0.addingTimeInterval(30))
        XCTAssertEqual(cronometro.estado, .pausado)
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(60)), 60, accuracy: 1e-9)
        XCTAssertNil(cronometro.horarioDoFim())
        XCTAssertFalse(cronometro.terminou(em: t0.addingTimeInterval(60)))

        cronometro.retomar(em: t0.addingTimeInterval(60))
        XCTAssertEqual(cronometro.estado, .rodando)
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(60)), 60, accuracy: 1e-9)
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(90)), 30, accuracy: 1e-9)
        XCTAssertFalse(cronometro.terminou(em: t0.addingTimeInterval(90)))
        XCTAssertEqual(cronometro.horarioDoFim(), t0.addingTimeInterval(120))
    }

    func testPausarSoTemEfeitoSeEstaRodando() {
        var parado = CronometroDescanso(duracao: 90)
        parado.pausar(em: t0)
        XCTAssertEqual(parado.estado, .parado)

        var rodando = CronometroDescanso(duracao: 90)
        rodando.iniciar(em: t0)
        rodando.retomar(em: t0.addingTimeInterval(5))
        XCTAssertEqual(rodando.estado, .rodando)
        XCTAssertEqual(rodando.restante(em: t0.addingTimeInterval(5)), 85, accuracy: 1e-9)
    }

    func testTerminadoEPausadoNaoContaComoTerminado() {
        var cronometro = CronometroDescanso(duracao: 30)
        cronometro.iniciar(em: t0)
        cronometro.pausar(em: t0.addingTimeInterval(30))  // faltava zero
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(30)), 0, accuracy: 1e-9)
        XCTAssertFalse(cronometro.terminou(em: t0.addingTimeInterval(30)))
    }

    func testAjustarAumentaORestante() {
        var cronometro = CronometroDescanso(duracao: 90)
        cronometro.iniciar(em: t0)
        cronometro.ajustar(segundos: 30, em: t0.addingTimeInterval(30))
        XCTAssertEqual(cronometro.estado, .rodando)
        XCTAssertEqual(cronometro.duracao, 120, accuracy: 1e-9)
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(30)), 90, accuracy: 1e-9)
        XCTAssertEqual(cronometro.horarioDoFim(), t0.addingTimeInterval(120))
    }

    func testAjustarNegativoAbaixoDeZeroFicaEmZero() {
        var cronometro = CronometroDescanso(duracao: 90)
        cronometro.iniciar(em: t0)
        cronometro.ajustar(segundos: -120, em: t0.addingTimeInterval(30))
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(30)), 0, accuracy: 1e-9)
        XCTAssertEqual(cronometro.duracao, 0, accuracy: 1e-9)
        XCTAssertTrue(cronometro.terminou(em: t0.addingTimeInterval(30)))
    }

    func testAjustarPausadoMoveOTempoCongelado() {
        var cronometro = CronometroDescanso(duracao: 60)
        cronometro.iniciar(em: t0)
        cronometro.pausar(em: t0.addingTimeInterval(20))  // faltava 40
        cronometro.ajustar(segundos: 10, em: t0.addingTimeInterval(20))
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(80)), 50, accuracy: 1e-9)
        XCTAssertEqual(cronometro.duracao, 70, accuracy: 1e-9)
    }

    func testAjustarParado() {
        var cronometro = CronometroDescanso(duracao: 90)
        cronometro.ajustar(segundos: -100, em: t0)
        XCTAssertEqual(cronometro.duracao, 0, accuracy: 1e-9)
        XCTAssertEqual(cronometro.restante(em: t0), 0, accuracy: 1e-9)
    }

    func testPularDeixaRestanteEmZeroAteIniciar() {
        var cronometro = CronometroDescanso(duracao: 90)
        cronometro.iniciar(em: t0)
        cronometro.pular()
        XCTAssertEqual(cronometro.estado, .parado)
        XCTAssertEqual(cronometro.restante(em: t0), 0, accuracy: 1e-9)
        XCTAssertNil(cronometro.horarioDoFim())
        XCTAssertEqual(cronometro.duracao, 90, accuracy: 1e-9)

        cronometro.iniciar(em: t0.addingTimeInterval(10))
        XCTAssertEqual(cronometro.restante(em: t0.addingTimeInterval(10)), 90, accuracy: 1e-9)
    }

    func testPularDePausado() {
        var cronometro = CronometroDescanso(duracao: 90)
        cronometro.iniciar(em: t0)
        cronometro.pausar(em: t0.addingTimeInterval(10))
        cronometro.pular()
        XCTAssertEqual(cronometro.estado, .parado)
        XCTAssertEqual(cronometro.restante(em: t0), 0, accuracy: 1e-9)
    }

    func testEquatable() {
        XCTAssertEqual(CronometroDescanso(duracao: 90), CronometroDescanso(duracao: 90))
        XCTAssertNotEqual(CronometroDescanso(duracao: 90), CronometroDescanso(duracao: 60))
    }
}