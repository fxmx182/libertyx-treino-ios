import Foundation

/// Angulos de uma articulacao, em GRAUS: flexao (giro em torno do eixo X),
/// abducao (em torno do eixo Z) e rotacao (em torno do eixo Y).
/// Codificado como array JSON [flexao, abducao, rotacao]; aceita tambem
/// [flexao] ou [flexao, abducao], completando com 0.
public struct Angulos: Codable, Equatable {
    public var flexao: Double
    public var abducao: Double
    public var rotacao: Double

    public init(_ flexao: Double, _ abducao: Double = 0, _ rotacao: Double = 0) {
        self.flexao = flexao
        self.abducao = abducao
        self.rotacao = rotacao
    }

    public static let zero = Angulos(0)

    public func encode(to encoder: Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(flexao)
        try container.encode(abducao)
        try container.encode(rotacao)
    }

    public init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        flexao = try container.decode(Double.self)
        abducao = (try? container.decode(Double.self)) ?? 0
        rotacao = (try? container.decode(Double.self)) ?? 0
    }
}