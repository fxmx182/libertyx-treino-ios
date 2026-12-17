import Foundation

/// O resumo que o app mostra quando o exercício acaba.
public struct ResumoDoExercicio: Codable, Equatable {
    /// Quantas séries foram concluídas.
    public var series: Int
    /// Soma das repetições (ou segundos) informadas.
    public var repeticoes: Int
    /// Soma de peso × repetição, só nas séries que têm os dois.
    public var volume: Double
    /// Quanto tempo levou: `fim - inicio`. `nil` enquanto não terminou.
    public var duracao: TimeInterval?

    public init(series: Int, repeticoes: Int, volume: Double, duracao: TimeInterval?) {
        self.series = series
        self.repeticoes = repeticoes
        self.volume = volume
        self.duracao = duracao
    }
}