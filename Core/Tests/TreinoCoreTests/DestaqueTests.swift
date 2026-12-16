import XCTest
@testable import TreinoCore

final class DestaqueTests: XCTestCase {
    private func chaves(_ musculo: GrupoMuscular) -> Set<String> {
        Set(musculo.segmentos.map(chaveDoSegmento))
    }

    func testPeito() {
        XCTAssertEqual(chaves(.peito), ["peito-ombroE", "peito-ombroD"])
    }

    func testCostas() {
        XCTAssertEqual(chaves(.costas), ["coluna-peito", "peito-ombroE", "peito-ombroD"])
    }

    func testOmbrosBicepsTricepsCompartilhamOmbroCotovelo() {
        let esperado: Set<String> = ["ombroE-cotoveloE", "ombroD-cotoveloD"]
        XCTAssertEqual(chaves(.ombros), esperado)
        XCTAssertEqual(chaves(.biceps), esperado)
        XCTAssertEqual(chaves(.triceps), esperado)
    }

    func testAntebraco() {
        XCTAssertEqual(chaves(.antebraco), ["cotoveloE-punhoE", "cotoveloD-punhoD"])
    }

    func testAbdomenObliquosLombar() {
        let esperado: Set<String> = ["quadril-coluna", "coluna-peito"]
        XCTAssertEqual(chaves(.abdomen), esperado)
        XCTAssertEqual(chaves(.obliquos), esperado)
        XCTAssertEqual(chaves(.lombar), esperado)
    }

    func testTrapezio() {
        XCTAssertEqual(chaves(.trapezio), ["peito-pescoco"])
    }

    func testMembrosInferiores() {
        let coxa: Set<String> = ["coxaE-joelhoE", "coxaD-joelhoD"]
        XCTAssertEqual(chaves(.quadriceps), coxa)
        XCTAssertEqual(chaves(.posteriores), coxa)
        XCTAssertEqual(chaves(.adutores), coxa)
        XCTAssertEqual(chaves(.abdutores), coxa)
        XCTAssertEqual(chaves(.gluteos), ["quadril-coxaE", "quadril-coxaD"])
        XCTAssertEqual(chaves(.panturrilhas), ["joelhoE-tornozeloE", "joelhoD-tornozeloD"])
    }

    func testSupinoReto() {
        let destaque = segmentosDestacados(primarios: [.peito], secundarios: [.triceps, .ombros])
        XCTAssertEqual(destaque.primarios, ["peito-ombroE", "peito-ombroD"])
        XCTAssertEqual(destaque.secundarios, ["ombroE-cotoveloE", "ombroD-cotoveloD"])
    }

    func testPrimarioVenceSecundario() {
        // costas já pinta peito-ombro; secundários [peito] não repete.
        let destaque = segmentosDestacados(primarios: [.costas], secundarios: [.peito])
        XCTAssertTrue(destaque.secundarios.isEmpty)
        XCTAssertEqual(destaque.primarios, ["coluna-peito", "peito-ombroE", "peito-ombroD"])
    }

    func testTodasAsChavesExistemNoEsqueleto() {
        let validas = Set(Esqueleto.segmentos.map(chaveDoSegmento))
        for musculo in GrupoMuscular.allCases {
            for chave in chaves(musculo) {
                XCTAssertTrue(validas.contains(chave), "\(musculo.rawValue): chave \(chave) não existe")
            }
        }
    }
}