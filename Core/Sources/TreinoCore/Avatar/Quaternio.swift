import Foundation

/// Quaternion proprio (o Core nao tem simd no Linux). Guardado como array
/// JSON [w, x, y, z] — a mesma ordem do `q` dos JSON da 007h.
public struct Quaternio: Codable, Equatable, Hashable {
    public var w: Double
    public var x: Double
    public var y: Double
    public var z: Double

    public init(_ w: Double, _ x: Double, _ y: Double, _ z: Double) {
        self.w = w
        self.x = x
        self.y = y
        self.z = z
    }

    public static let identidade = Quaternio(1, 0, 0, 0)

    /// Interpolacao esferica entre dois quaternions, pelo CAMINHO CURTO
    /// (inverte `b` quando o produto escalar e negativo). Em giros quase
    /// iguais cai no lerp linear com renormalizacao.
    public static func slerp(_ a: Quaternio, _ b: Quaternio, _ u: Double) -> Quaternio {
        var produto = a.w * b.w + a.x * b.x + a.y * b.y + a.z * b.z
        var curto = b
        if produto < 0 {
            produto = -produto
            curto = Quaternio(-b.w, -b.x, -b.y, -b.z)
        }
        if produto > 0.9995 {
            return Quaternio(a.w + (curto.w - a.w) * u,
                             a.x + (curto.x - a.x) * u,
                             a.y + (curto.y - a.y) * u,
                             a.z + (curto.z - a.z) * u).normalizado
        }
        let theta0 = acos(produto)
        let theta = theta0 * u
        let seno = sin(theta0)
        let sA = sin(theta0 - theta) / seno
        let sB = sin(theta) / seno
        return Quaternio(a.w * sA + curto.w * sB,
                         a.x * sA + curto.x * sB,
                         a.y * sA + curto.y * sB,
                         a.z * sA + curto.z * sB)
    }

    /// Mesmo quaternion com norma 1 (os quadros do JSON tem 5 casas).
    public var normalizado: Quaternio {
        let norma = (w * w + x * x + y * y + z * z).squareRoot()
        guard norma > 1e-12 else { return .identidade }
        return Quaternio(w / norma, x / norma, y / norma, z / norma)
    }

    // Codificacao como array JSON [w, x, y, z].
    public func encode(to encoder: Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(w)
        try container.encode(x)
        try container.encode(y)
        try container.encode(z)
    }

    public init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        w = try container.decode(Double.self)
        x = try container.decode(Double.self)
        y = try container.decode(Double.self)
        z = try container.decode(Double.self)
    }
}