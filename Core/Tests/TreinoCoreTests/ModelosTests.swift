import XCTest
@testable import TreinoCore

final class ModelosTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 5_000)

    func testVolumeDaSerie() {
        let serie = SerieRegistrada(peso: 80, repeticoes: 5)
        XCTAssertEqual(serie.volume, 400, accuracy: 1e-9)
        XCTAssertEqual(serie.tipo, .normal)
        XCTAssertFalse(serie.concluida)
        XCTAssertNil(serie.rpe)
    }

    func testVolumeTotalIgnoraAquecimentoESeriesNaoConcluidas() {
        let aquecimento = SerieRegistrada(tipo: .aquecimento, peso: 20, repeticoes: 10, concluida: true)
        let normal = SerieRegistrada(peso: 80, repeticoes: 5, concluida: true)
        let falha = SerieRegistrada(tipo: .falha, peso: 60, repeticoes: 3, concluida: true)
        let naoConcluida = SerieRegistrada(peso: 100, repeticoes: 8)
        let treino = Treino(
            nome: "Peito",
            inicio: t0,
            exercicios: [ExercicioNoTreino(exercicioID: "supino-reto", series: [aquecimento, normal, falha, naoConcluida])]
        )

        XCTAssertEqual(treino.volumeTotal, 400 + 180, accuracy: 1e-9)
        XCTAssertEqual(treino.seriesConcluidas, 2)
    }

    func testDuracaoSoDepoisDeTerminar() {
        let emAndamento = Treino(nome: "Costas", inicio: t0)
        XCTAssertNil(emAndamento.duracao)

        let terminado = Treino(nome: "Costas", inicio: t0, fim: t0.addingTimeInterval(3600))
        XCTAssertEqual(terminado.duracao ?? 0, 3600, accuracy: 1e-9)
    }

    func testPadroesDeExercicio() {
        let exercicio = ExercicioNoTreino(exercicioID: "agachamento-livre")
        XCTAssertEqual(exercicio.descansoSegundos, 90)
        XCTAssertEqual(exercicio.series, [])
        XCTAssertEqual(exercicio.observacao, "")
    }

    func testCodificarEDecodificarUmTreinoEmJSON() throws {
        let treino = Treino(
            nome: "Pernas — segunda",
            inicio: t0,
            fim: t0.addingTimeInterval(4500),
            exercicios: [
                ExercicioNoTreino(
                    exercicioID: "agachamento-livre",
                    series: [
                        SerieRegistrada(tipo: .aquecimento, peso: 40, repeticoes: 8, concluida: true),
                        SerieRegistrada(peso: 100, repeticoes: 5, rpe: 8, concluida: true),
                        SerieRegistrada(tipo: .dropset, peso: 70, repeticoes: 12),
                    ],
                    descansoSegundos: 180,
                    observacao: "subir devagar"
                ),
            ]
        )

        let json = try JSONEncoder().encode(treino)
        let deVolta = try JSONDecoder().decode(Treino.self, from: json)

        XCTAssertEqual(deVolta, treino)
        XCTAssertEqual(deVolta.volumeTotal, 500, accuracy: 1e-9)
        XCTAssertEqual(deVolta.exercicios.first?.series[1].rpe ?? -1, 8, accuracy: 1e-9)
        XCTAssertEqual(deVolta.exercicios.first?.observacao, "subir devagar")
    }

    func testTodosOsTiposDeSerieSaoCodificaveis() throws {
        for tipo in TipoDeSerie.allCases {
            let dados = try JSONEncoder().encode(tipo)
            XCTAssertEqual(try JSONDecoder().decode(TipoDeSerie.self, from: dados), tipo)
        }
    }
}