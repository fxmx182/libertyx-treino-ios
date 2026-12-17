import XCTest
@testable import TreinoCore

/// Preferencias: padroes (60 s, som e vibracao ligados) e o limite 15...300.
final class PreferenciasDeTreinoTests: XCTestCase {
    func testPadroes() {
        let preferencias = PreferenciasDeTreino()
        XCTAssertEqual(preferencias.descansoPadrao, 60, accuracy: 1e-9)
        XCTAssertNil(preferencias.seriesPadrao, "nil = usa o do exercicio")
        XCTAssertTrue(preferencias.som)
        XCTAssertTrue(preferencias.vibracao)
    }

    func testDescansoLimitadoAoCriar() {
        XCTAssertEqual(PreferenciasDeTreino(descansoPadrao: 5).descansoPadrao, 15, accuracy: 1e-9)
        XCTAssertEqual(PreferenciasDeTreino(descansoPadrao: 900).descansoPadrao, 300, accuracy: 1e-9)
        XCTAssertEqual(PreferenciasDeTreino(descansoPadrao: 90).descansoPadrao, 90, accuracy: 1e-9)
    }

    func testDescansoLimitadoAoMudar() {
        var preferencias = PreferenciasDeTreino()
        preferencias.descansoPadrao = 30
        XCTAssertEqual(preferencias.descansoPadrao, 30, accuracy: 1e-9)
        preferencias.descansoPadrao = 5
        XCTAssertEqual(preferencias.descansoPadrao, 15, accuracy: 1e-9)
        preferencias.descansoPadrao = 1_000
        XCTAssertEqual(preferencias.descansoPadrao, 300, accuracy: 1e-9)
    }

    func testCodificarEDecodificarSemPerderLimites() throws {
        let preferencias = PreferenciasDeTreino(descansoPadrao: 45, seriesPadrao: 5, som: false, vibracao: false)
        let volta = try JSONDecoder().decode(PreferenciasDeTreino.self, from: JSONEncoder().encode(preferencias))
        XCTAssertEqual(volta, preferencias)
        XCTAssertEqual(volta.descansoPadrao, 45, accuracy: 1e-9)
        XCTAssertEqual(volta.seriesPadrao, 5)
        XCTAssertFalse(volta.som)
        XCTAssertFalse(volta.vibracao)
    }

    func testCamposQueFaltamNoJSONUsamOsPadroes() throws {
        let json = Data("{}".utf8)
        let preferencias = try JSONDecoder().decode(PreferenciasDeTreino.self, from: json)
        XCTAssertEqual(preferencias.descansoPadrao, 60, accuracy: 1e-9)
        XCTAssertNil(preferencias.seriesPadrao)
        XCTAssertTrue(preferencias.som)
        XCTAssertTrue(preferencias.vibracao)

        // Descanso absurdo no arquivo tambem e limitado.
        let ruim = Data(#"{"descansoPadrao": 2}"#.utf8)
        XCTAssertEqual(try JSONDecoder().decode(PreferenciasDeTreino.self, from: ruim).descansoPadrao, 15, accuracy: 1e-9)
    }

    func testPreferenciasAlimentamASessao() {
        let preferencias = PreferenciasDeTreino(descansoPadrao: 120, seriesPadrao: 4)
        let sessao = SessaoDeExercicio(exercicioID: "x", totalDeSeries: preferencias.seriesPadrao ?? 3,
                                      descanso: preferencias.descansoPadrao)
        XCTAssertEqual(sessao.totalDeSeries, 4)
        XCTAssertEqual(sessao.descansoPadrao, 120, accuracy: 1e-9)
    }
}