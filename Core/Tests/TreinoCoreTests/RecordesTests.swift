import XCTest
@testable import TreinoCore

final class RecordesTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 10_000)

    func testSemSerieValidaDevolveNil() {
        let recordes = calcularRecordes(exercicioID: "supino-reto", treinos: [])
        XCTAssertEqual(recordes, Recordes())
    }

    func testIgnoraOutroExercicio() {
        let treino = Treino(nome: "A", inicio: t0, exercicios: [
            ExercicioNoTreino(exercicioID: "agachamento-livre", series: [
                SerieRegistrada(peso: 200, repeticoes: 3, concluida: true)
            ])
        ])
        XCTAssertEqual(calcularRecordes(exercicioID: "supino-reto", treinos: [treino]), Recordes())
    }

    func testRecordesSimples() {
        let treino = Treino(nome: "A", inicio: t0, exercicios: [
            ExercicioNoTreino(exercicioID: "supino-reto", series: [
                SerieRegistrada(peso: 60, repeticoes: 10, concluida: true),
                SerieRegistrada(peso: 80, repeticoes: 5, concluida: true),
                SerieRegistrada(peso: 70, repeticoes: 8),  // nao concluida
            ])
        ])
        let recordes = calcularRecordes(exercicioID: "supino-reto", treinos: [treino])
        XCTAssertEqual(recordes.maiorPeso ?? 0, 80, accuracy: 1e-9)
        XCTAssertEqual(recordes.maiorVolumeSerie ?? 0, 600, accuracy: 1e-9)
        // Epley: 80 * (1 + 5/30) = 93.33
        XCTAssertEqual(recordes.melhorUmRM ?? 0, 93.3333, accuracy: 1e-3)
    }

    func testIgnoraAquecimentoEPesoZero() {
        let treino = Treino(nome: "A", inicio: t0, exercicios: [
            ExercicioNoTreino(exercicioID: "supino-reto", series: [
                SerieRegistrada(tipo: .aquecimento, peso: 120, repeticoes: 5, concluida: true),
                SerieRegistrada(peso: 0, repeticoes: 5, concluida: true),
                SerieRegistrada(peso: 50, repeticoes: 0, concluida: true),
                SerieRegistrada(peso: 75, repeticoes: 6, concluida: true),
            ])
        ])
        let recordes = calcularRecordes(exercicioID: "supino-reto", treinos: [treino])
        XCTAssertEqual(recordes.maiorPeso ?? 0, 75, accuracy: 1e-9)
        XCTAssertEqual(recordes.melhorUmRM ?? 0, 90, accuracy: 1e-9)  // 75 * 1.2
        XCTAssertEqual(recordes.maiorVolumeSerie ?? 0, 450, accuracy: 1e-9)
    }

    func testMaisDeDozeRepeticoesNaoViraUmRM() {
        let treino = Treino(nome: "A", inicio: t0, exercicios: [
            ExercicioNoTreino(exercicioID: "agachamento-livre", series: [
                SerieRegistrada(peso: 90, repeticoes: 15, concluida: true),  // 1RM nao confiavel
                SerieRegistrada(peso: 100, repeticoes: 4, concluida: true),
            ])
        ])
        let recordes = calcularRecordes(exercicioID: "agachamento-livre", treinos: [treino])
        XCTAssertEqual(recordes.maiorPeso ?? 0, 100, accuracy: 1e-9)
        XCTAssertEqual(recordes.melhorUmRM ?? 0, 113.3333, accuracy: 1e-3)  // 100 * 1.4
    }

    func testSoUmaRepeticaoJaEOneRM() {
        let treino = Treino(nome: "A", inicio: t0, exercicios: [
            ExercicioNoTreino(exercicioID: "terra", series: [
                SerieRegistrada(peso: 180, repeticoes: 1, concluida: true)
            ])
        ])
        let recordes = calcularRecordes(exercicioID: "terra", treinos: [treino])
        XCTAssertEqual(recordes.melhorUmRM ?? 0, 180, accuracy: 1e-9)
    }

    func testVarreVariosTreinos() {
        let treinoAntigo = Treino(nome: "Antigo", inicio: t0, exercicios: [
            ExercicioNoTreino(exercicioID: "supino-reto", series: [
                SerieRegistrada(peso: 90, repeticoes: 5, concluida: true)
            ])
        ])
        let treinoNovo = Treino(nome: "Novo", inicio: t0.addingTimeInterval(86_400), exercicios: [
            ExercicioNoTreino(exercicioID: "supino-reto", series: [
                SerieRegistrada(peso: 95, repeticoes: 3, concluida: true)
            ])
        ])
        let recordes = calcularRecordes(exercicioID: "supino-reto", treinos: [treinoAntigo, treinoNovo])
        XCTAssertEqual(recordes.maiorPeso ?? 0, 95, accuracy: 1e-9)
        XCTAssertEqual(recordes.maiorVolumeSerie ?? 0, 450, accuracy: 1e-9)
        XCTAssertEqual(recordes.melhorUmRM ?? 0, 105, accuracy: 1e-9)  // Epley com 90 kg x 5
    }
}