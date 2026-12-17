import Foundation

/// Uma série que a pessoa fez (e já concluiu).
///
/// `repeticoes` e `peso` podem faltar: em exercício de tempo (prancha) o peso
/// não existe; em peso do corpo a repetição pode nem ser contada.
public struct SerieFeita: Codable, Equatable {
    /// Número da série, 1-based.
    public var numero: Int
    /// Repetições (ou segundos, em `.tempo`); `nil` se não foi informado.
    public var repeticoes: Int?
    /// Peso em kg; `nil` se não foi informado.
    public var peso: Double?
    public var horario: Date

    public init(numero: Int, repeticoes: Int? = nil, peso: Double? = nil, horario: Date) {
        self.numero = numero
        self.repeticoes = repeticoes
        self.peso = peso
        self.horario = horario
    }

    /// Volume desta série: só sai número quando temos peso E repetição.
    public var volume: Double? {
        guard let peso, peso > 0, let repeticoes, repeticoes > 0 else { return nil }
        return peso * Double(repeticoes)
    }
}