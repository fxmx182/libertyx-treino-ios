import Foundation

/// Ponto/vetor 3D em metros. Y para cima, Z para a frente (para onde o avatar
/// olha), X para a esquerda do avatar. Codificado como array JSON [x, y, z].
public struct Vetor3: Codable, Equatable, Hashable {
    public var x: Double
    public var y: Double
    public var z: Double

    public init(_ x: Double, _ y: Double, _ z: Double) {
        self.x = x
        self.y = y
        self.z = z
    }

    public static let zero = Vetor3(0, 0, 0)

    public static func + (a: Vetor3, b: Vetor3) -> Vetor3 {
        Vetor3(a.x + b.x, a.y + b.y, a.z + b.z)
    }

    public static func - (a: Vetor3, b: Vetor3) -> Vetor3 {
        Vetor3(a.x - b.x, a.y - b.y, a.z - b.z)
    }

    public static func * (a: Vetor3, k: Double) -> Vetor3 {
        Vetor3(a.x * k, a.y * k, a.z * k)
    }

    public var comprimento: Double {
        (x * x + y * y + z * z).squareRoot()
    }

    public func distancia(ate outro: Vetor3) -> Double {
        (self - outro).comprimento
    }

    // Codificação como array JSON [x, y, z].
    public func encode(to encoder: Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(x)
        try container.encode(y)
        try container.encode(z)
    }

    public init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        x = try container.decode(Double.self)
        y = try container.decode(Double.self)
        z = try container.decode(Double.self)
    }
}