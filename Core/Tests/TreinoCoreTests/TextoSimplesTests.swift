import XCTest
@testable import TreinoCore

/// `TextoSimples.deMarkdown`: a prévia da conversa não pode mostrar markdown cru.
final class TextoSimplesTests: XCTestCase {
    func testTextoSimplesPassaIgual() {
        XCTAssertEqual(TextoSimples.deMarkdown("Monte meu treino de peito"),
                       "Monte meu treino de peito")
    }

    func testTiraNegritoEItalico() {
        XCTAssertEqual(TextoSimples.deMarkdown("**120–160 g por dia**, em 4 refeições"),
                       "120–160 g por dia, em 4 refeições")
        XCTAssertEqual(TextoSimples.deMarkdown("__peso__ livre"), "peso livre")
    }

    func testTiraTitulosDoInicioDaLinha() {
        XCTAssertEqual(TextoSimples.deMarkdown("## Treino de peito"), "Treino de peito")
        XCTAssertEqual(TextoSimples.deMarkdown("###O topo"), "O topo")
    }

    func testTiraMarcadoresDeLista() {
        XCTAssertEqual(TextoSimples.deMarkdown("- Supino reto: 4 × 8–12"),
                       "Supino reto: 4 × 8–12")
        XCTAssertEqual(TextoSimples.deMarkdown("* Crucifixo na máquina"), "Crucifixo na máquina")
        XCTAssertEqual(TextoSimples.deMarkdown("+ Tríceps na polia"), "Tríceps na polia")
    }

    func testJuntaLinhasComSeparadorESomeVazias() {
        let texto = """
        **Treino de peito**

        - Supino reto: 4 × 8–12, 60 kg
        - Supino inclinado: 3 × 10–12

        Descanse 90 s.
        """
        XCTAssertEqual(TextoSimples.deMarkdown(texto),
                       "Treino de peito · Supino reto: 4 × 8–12, 60 kg · Supino inclinado: 3 × 10–12 · Descanse 90 s.")
    }

    func testVazioDaVazio() {
        XCTAssertEqual(TextoSimples.deMarkdown(""), "")
        XCTAssertEqual(TextoSimples.deMarkdown("  \n\n  "), "")
    }
}