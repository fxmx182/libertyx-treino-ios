import Foundation

/// Tipo da série, para separar aquecimento e trabalho de verdade.
public enum TipoDeSerie: String, Codable, CaseIterable {
    case aquecimento
    case normal
    case falha
    case dropset
}

/// Uma série executada (ou ainda não).
public struct SerieRegistrada: Codable, Equatable, Identifiable {
    public var id: UUID
    public var tipo: TipoDeSerie
    public var peso: Double          // kg
    public var repeticoes: Int
    public var rpe: Double?          // 6...10, opcional
    public var concluida: Bool

    public init(id: UUID = UUID(), tipo: TipoDeSerie = .normal, peso: Double, repeticoes: Int, rpe: Double? = nil, concluida: Bool = false) {
        self.id = id
        self.tipo = tipo
        self.peso = peso
        self.repeticoes = repeticoes
        self.rpe = rpe
        self.concluida = concluida
    }

    public var volume: Double { get { peso * Double(repeticoes) } }
}

/// Um exercício dentro do treino, com as séries do dia.
public struct ExercicioNoTreino: Codable, Equatable, Identifiable {
    public var id: UUID
    public var exercicioID: String       // ex.: "agachamento-livre"
    public var series: [SerieRegistrada]
    public var descansoSegundos: Int     // padrão 90
    public var observacao: String

    public init(id: UUID = UUID(), exercicioID: String, series: [SerieRegistrada] = [], descansoSegundos: Int = 90, observacao: String = "") {
        self.id = id
        self.exercicioID = exercicioID
        self.series = series
        self.descansoSegundos = descansoSegundos
        self.observacao = observacao
    }
}

/// O treino em si: nome, quando começou e acabou, e os exercícios.
public struct Treino: Codable, Equatable, Identifiable {
    public var id: UUID
    public var nome: String
    public var inicio: Date
    public var fim: Date?
    public var exercicios: [ExercicioNoTreino]

    public init(id: UUID = UUID(), nome: String, inicio: Date, fim: Date? = nil, exercicios: [ExercicioNoTreino] = []) {
        self.id = id
        self.nome = nome
        self.inicio = inicio
        self.fim = fim
        self.exercicios = exercicios
    }

    /// Soma do volume das séries concluídas que não são aquecimento.
    public var volumeTotal: Double {
        get { seriesTrabalho().reduce(0) { $0 + $1.volume } }
    }

    /// Quantidade de séries concluídas que não são aquecimento.
    public var seriesConcluidas: Int {
        get { seriesTrabalho().count }
    }

    /// Duração do treino; `nil` enquanto não terminou.
    public var duracao: TimeInterval? {
        get { fim?.timeIntervalSince(inicio) }
    }

    private func seriesTrabalho() -> [SerieRegistrada] {
        exercicios.flatMap { $0.series }.filter { $0.concluida && $0.tipo != .aquecimento }
    }
}