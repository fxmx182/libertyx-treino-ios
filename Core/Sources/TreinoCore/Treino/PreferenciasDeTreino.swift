import Foundation

/// Ajustes do treino, guardados entre execuções.
public struct PreferenciasDeTreino: Codable, Equatable {
    public static let descansoMinimo: TimeInterval = 15
    public static let descansoMaximo: TimeInterval = 300

    /// Descanso entre séries, em segundos (15...300).
    public var descansoPadrao: TimeInterval {
        didSet { descansoPadrao = Self.limitarDescanso(descansoPadrao) }
    }
    /// `nil` = usa o `seriesPadrao` do exercício.
    public var seriesPadrao: Int?
    public var som: Bool
    public var vibracao: Bool

    public init(descansoPadrao: TimeInterval = 60, seriesPadrao: Int? = nil,
                som: Bool = true, vibracao: Bool = true) {
        self.descansoPadrao = PreferenciasDeTreino.limitarDescanso(descansoPadrao)
        self.seriesPadrao = seriesPadrao
        self.som = som
        self.vibracao = vibracao
    }

    public init(from decoder: Decoder) throws {
        let chaves = try decoder.container(keyedBy: CodingKeys.self)
        descansoPadrao = PreferenciasDeTreino.limitarDescanso(
            try chaves.decodeIfPresent(TimeInterval.self, forKey: .descansoPadrao) ?? 60)
        seriesPadrao = try chaves.decodeIfPresent(Int.self, forKey: .seriesPadrao)
        som = try chaves.decodeIfPresent(Bool.self, forKey: .som) ?? true
        vibracao = try chaves.decodeIfPresent(Bool.self, forKey: .vibracao) ?? true
    }

    /// Traz o descanso para dentro de 15...300.
    public static func limitarDescanso(_ segundos: TimeInterval) -> TimeInterval {
        return min(descansoMaximo, max(descansoMinimo, segundos))
    }
}