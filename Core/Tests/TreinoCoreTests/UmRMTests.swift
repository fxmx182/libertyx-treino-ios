import XCTest
@testable import TreinoCore

final class UmRMTests: XCTestCase {
    func testValoresInvalidos() {
        XCTAssertNil(estimarUmRM(peso: 0, repeticoes: 5))
        XCTAssertNil(estimarUmRM(peso: -10, repeticoes: 5))
        XCTAssertNil(estimarUmRM(peso: 100, repeticoes: 0))
        XCTAssertNil(estimarUmRM(peso: 100, repeticoes: -3))
    }

    func testMaisDeDozeRepeticoesNaoEConfialvel() {
        XCTAssertNil(estimarUmRM(peso: 100, repeticoes: 13))
        XCTAssertNil(estimarUmRM(peso: 100, repeticoes: 20, formula: .brzycki))
    }

    func testUmaRepeticaoDevolveOPesoNasDuasFormulas() {
        XCTAssertEqual(estimarUmRM(peso: 100, repeticoes: 1) ?? -1, 100, accuracy: 1e-9)
        XCTAssertEqual(estimarUmRM(peso: 100, repeticoes: 1, formula: .brzycki) ?? -1, 100, accuracy: 1e-9)
    }

    func testEpley() {
        XCTAssertEqual(estimarUmRM(peso: 100, repeticoes: 5) ?? -1, 116.666666, accuracy: 1e-6)
        XCTAssertEqual(estimarUmRM(peso: 100, repeticoes: 12) ?? -1, 140, accuracy: 1e-9)
    }

    func testBrzycki() {
        XCTAssertEqual(estimarUmRM(peso: 100, repeticoes: 5, formula: .brzycki) ?? -1, 112.5, accuracy: 1e-9)
        XCTAssertEqual(estimarUmRM(peso: 100, repeticoes: 12, formula: .brzycki) ?? -1, 144, accuracy: 1e-9)
    }

    func testTodasAsFormulasSaoCodificaveis() throws {
        for formula in FormulaUmRM.allCases {
            let dados = try JSONEncoder().encode(formula)
            XCTAssertEqual(try JSONDecoder().decode(FormulaUmRM.self, from: dados), formula)
        }
    }
}