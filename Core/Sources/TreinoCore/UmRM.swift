import Foundation

/// Fórmulas disponíveis para estimar o 1RM (uma repetição máxima).
public enum FormulaUmRM: String, Codable, CaseIterable {
    case epley
    case brzycki
}

/// Estimativa de 1RM em kg. Devolve `nil` quando a estimativa não é confiável:
/// peso ou repetições não positivos, ou mais de 12 repetições (zona de resistência).
public func estimarUmRM(peso: Double, repeticoes: Int, formula: FormulaUmRM = .epley) -> Double? {
    if peso <= 0 || repeticoes <= 0 || repeticoes > 12 { return nil }
    if repeticoes == 1 { return peso }
    switch formula {
    case .epley:
        return peso * (1 + Double(repeticoes) / 30)
    case .brzycki:
        return peso * 36 / Double(37 - repeticoes)
    }
}