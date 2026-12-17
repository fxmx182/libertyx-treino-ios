import XCTest
@testable import TreinoCore

/// A sugestão de repetições e peso da série em curso.
final class SugestaoDeSerieTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 7_000)

    private func registro(series: [SerieFeita]) -> RegistroDeExercicio {
        RegistroDeExercicio(exercicioID: "rosca-direta", nomeDoExercicio: "Rosca direta",
                            data: t0, series: series, duracao: 120)
    }

    func testNadaFeitoNaoSugereNada() {
        let sugestao = SugestaoDeSeries.de(anterior: nil, historico: nil)
        XCTAssertNil(sugestao.repeticoes)
        XCTAssertNil(sugestao.peso)
    }

    func testUltimaSerieDaSessaoManda() {
        let sugestao = SugestaoDeSeries.de(anterior: SerieFeita(numero: 2, repeticoes: 9, peso: 22, horario: t0),
                                          historico: registro(series: [SerieFeita(numero: 1, repeticoes: 12,
                                                                                 peso: 20, horario: t0)]))
        XCTAssertEqual(sugestao.repeticoes, 9)
        XCTAssertEqual(sugestao.peso, 22)
    }

    func testOQueFaltaVemDoUltimoRegistroDoHistorico() {
        // A serie da sessao so contou repeticao; o peso vem do historico.
        let sugestao = SugestaoDeSeries.de(anterior: SerieFeita(numero: 1, repeticoes: 15, peso: nil, horario: t0),
                                          historico: registro(series: [SerieFeita(numero: 1, repeticoes: 10,
                                                                                 peso: 30, horario: t0)]))
        XCTAssertEqual(sugestao.repeticoes, 15)
        XCTAssertEqual(sugestao.peso, 30)
    }

    func testHistoricoSoQuandoNaoTemSerieNaSessao() {
        let sugestao = SugestaoDeSeries.de(anterior: nil,
                                          historico: registro(series: [SerieFeita(numero: 1, repeticoes: 8,
                                                                                 peso: 10, horario: t0)]))
        XCTAssertEqual(sugestao.repeticoes, 8)
        XCTAssertEqual(sugestao.peso, 10)
    }

    func testDaSessaoUsaAUltimaSerieFeita() {
        var sessao = SessaoDeExercicio(exercicioID: "rosca-direta", totalDeSeries: 4, descanso: 60)
        sessao.concluirSerie(repeticoes: 12, peso: 25, em: t0)
        let sugestao = SugestaoDeSeries.daSessao(sessao, historico: nil)
        XCTAssertEqual(sugestao.repeticoes, 12)
        XCTAssertEqual(sugestao.peso, 25)

        let vazia = SessaoDeExercicio(exercicioID: "rosca-direta", totalDeSeries: 4, descanso: 60)
        let primeira = SugestaoDeSeries.daSessao(vazia, historico: nil)
        XCTAssertNil(primeira.repeticoes)
        XCTAssertNil(primeira.peso)
    }
}