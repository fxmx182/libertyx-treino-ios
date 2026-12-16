import XCTest
@testable import TreinoCore

final class AnilhasTests: XCTestCase {
    func testCemKgComBarraDeVinte() {
        let resultado = CalculadoraDeAnilhas().calcular(pesoTotal: 100)
        XCTAssertEqual(resultado.porLado, [25, 15])
        XCTAssertEqual(resultado.pesoAlcancado, 100, accuracy: 1e-9)
        XCTAssertTrue(resultado.exato)
    }

    func testNaoPassaDoPedido() {
        let resultado = CalculadoraDeAnilhas().calcular(pesoTotal: 101)
        XCTAssertEqual(resultado.porLado, [25, 15])
        XCTAssertEqual(resultado.pesoAlcancado, 100, accuracy: 1e-9)
        XCTAssertFalse(resultado.exato)
    }

    func testNuncaAcimaDoPedidoEmNenhumPeso() {
        let calc = CalculadoraDeAnilhas()
        for peso in stride(from: 20.0, through: 300.0, by: 0.5) {
            let resultado = calc.calcular(pesoTotal: peso)
            XCTAssertLessThanOrEqual(resultado.pesoAlcancado, peso + 1e-9, "passou do pedido em \(peso) kg")
        }
    }

    func testPesoIgualOuAbaixoDaBarra() {
        let calc = CalculadoraDeAnilhas()
        let abaixo = calc.calcular(pesoTotal: 15)
        XCTAssertEqual(abaixo.porLado, [])
        XCTAssertEqual(abaixo.pesoAlcancado, 20, accuracy: 1e-9)
        XCTAssertFalse(abaixo.exato)

        let igual = calc.calcular(pesoTotal: 20)
        XCTAssertEqual(igual.porLado, [])
        XCTAssertEqual(igual.pesoAlcancado, 20, accuracy: 1e-9)
        XCTAssertTrue(igual.exato)
    }

    func testAnilhaQuaseTantona() {
        let resultado = CalculadoraDeAnilhas().calcular(pesoTotal: 25)
        XCTAssertEqual(resultado.porLado, [2.5])
        XCTAssertEqual(resultado.pesoAlcancado, 25, accuracy: 1e-9)
        XCTAssertTrue(resultado.exato)
    }

    func testAnilhasPequenasCompletaCargaFracionada() {
        let resultado = CalculadoraDeAnilhas().calcular(pesoTotal: 82.5)
        XCTAssertEqual(resultado.porLado, [25, 5, 1.25])
        XCTAssertEqual(resultado.pesoAlcancado, 82.5, accuracy: 1e-9)
        XCTAssertTrue(resultado.exato)
    }

    func testQuantidadeIlimitadaDeCadaAnilha() {
        let resultado = CalculadoraDeAnilhas().calcular(pesoTotal: 200)
        XCTAssertEqual(resultado.porLado, [25, 25, 25, 15])
        XCTAssertEqual(resultado.pesoAlcancado, 200, accuracy: 1e-9)
    }

    func testOrdemDaListaNaoImporta() {
        let embaralhado = CalculadoraDeAnilhas(anilhasDisponiveis: [1.25, 25, 10, 15])
        XCTAssertEqual(embaralhado.calcular(pesoTotal: 100).porLado, [25, 15])
    }

    func testAnilhasNegativasSaoIgnoradas() {
        let calc = CalculadoraDeAnilhas(anilhasDisponiveis: [25, -5, 10])
        XCTAssertEqual(calc.calcular(pesoTotal: 60).porLado, [10, 10])
    }

    func testBarraCustomizada() {
        let calc = CalculadoraDeAnilhas(pesoBarra: 15)
        let resultado = calc.calcular(pesoTotal: 35)
        XCTAssertEqual(resultado.porLado, [10])
        XCTAssertEqual(resultado.pesoAlcancado, 35, accuracy: 1e-9)
        XCTAssertTrue(resultado.exato)
    }

    func testSemAnilhasDisponiveis() {
        let resultado = CalculadoraDeAnilhas(anilhasDisponiveis: []).calcular(pesoTotal: 100)
        XCTAssertEqual(resultado.porLado, [])
        XCTAssertEqual(resultado.pesoAlcancado, 20, accuracy: 1e-9)
        XCTAssertFalse(resultado.exato)
    }
}