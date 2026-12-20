import XCTest
@testable import TreinoCore

final class EntradaNumericaTests: XCTestCase {
    private func peso(_ texto: String = "") -> EntradaNumerica {
        EntradaNumerica(texto: texto, casasDecimais: 2, maximo: 999)
    }

    func testLeVirgulaEPonto() {
        XCTAssertEqual(EntradaNumerica.ler("42,5"), 42.5)
        XCTAssertEqual(EntradaNumerica.ler("42.5"), 42.5)
        XCTAssertEqual(EntradaNumerica.ler("42,"), 42)
        XCTAssertEqual(EntradaNumerica.ler(" 40 "), 40)
        XCTAssertNil(EntradaNumerica.ler(""))
        XCTAssertNil(EntradaNumerica.ler("1.000,5"))
        XCTAssertNil(EntradaNumerica.ler("abc"))
    }

    func testFormata() {
        XCTAssertEqual(EntradaNumerica.formatar(40, casas: 2), "40")
        XCTAssertEqual(EntradaNumerica.formatar(42.5, casas: 2), "42,5")
        XCTAssertEqual(EntradaNumerica.formatar(1.25, casas: 2), "1,25")
        XCTAssertEqual(EntradaNumerica.formatar(12, casas: 0), "12")
    }

    func testPrimeiraTeclaTrocaOValorQueVeio() {
        var e = peso("40")
        XCTAssertTrue(e.substituir)
        e.digitar(5)
        e.digitar(0)
        XCTAssertEqual(e.texto, "50")
        XCTAssertEqual(e.valor, 50)
    }

    func testVirgulaECasas() {
        var e = peso()
        e.digitar(4); e.digitar(2); e.virgula(); e.digitar(5)
        XCTAssertEqual(e.valor, 42.5)
        e.digitar(0); e.digitar(9)  // a terceira casa não entra
        XCTAssertEqual(e.texto, "42,50")
        e.virgula()
        XCTAssertEqual(e.texto, "42,50")
    }

    func testVirgulaNoComecoViraZeroVirgula() {
        var e = peso("10")
        e.virgula(); e.digitar(5)
        XCTAssertEqual(e.texto, "0,5")
    }

    func testRepeticoesNaoTemVirgulaNemZeroNaFrente() {
        var e = EntradaNumerica(texto: "", casasDecimais: 0, maximo: 999)
        e.digitar(0); e.digitar(8)
        e.virgula()
        XCTAssertEqual(e.texto, "8")
    }

    func testMaximo() {
        var e = peso()
        e.digitar(9); e.digitar(9); e.digitar(9); e.digitar(9)
        XCTAssertEqual(e.texto, "999")
        e.somar(10)
        XCTAssertEqual(e.valor, 999)
    }

    func testApagarELimpar() {
        var e = peso("42,5")
        e.apagar()
        XCTAssertEqual(e.texto, "42,")
        e.apagar(); e.apagar()
        XCTAssertEqual(e.texto, "4")
        e.limpar()
        XCTAssertNil(e.valor)
    }

    func testAtalhosNuncaFicamNegativos() {
        var e = peso("2,5")
        e.somar(-5)
        XCTAssertEqual(e.texto, "0")
        e.somar(2.5); e.somar(2.5)
        XCTAssertEqual(e.texto, "5")
        e.digitar(1)  // depois do atalho, a tecla continua o número
        XCTAssertEqual(e.texto, "51")
    }
}
