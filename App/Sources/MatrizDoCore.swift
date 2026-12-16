import SceneKit
import simd
import TreinoCore

/// Ponte entre os tipos do Core (sem simd, roda no Linux) e o SceneKit.
enum MatrizDoCore {
    /// Matriz local (column-major, como o SceneKit pede em `simdTransform`)
    /// a partir da translacao e do quaternion do Core. O `simd_quatf` e
    /// [w, x, y, z], a mesma ordem do JSON da 007h.
    static func local(t: Vetor3, q: Quaternio) -> simd_float4x4 {
        var matriz = simd_matrix(simd_quatf(Float(q.w), Float(q.x), Float(q.y), Float(q.z)))
        matriz.columns.3 = SIMD4<Float>(Float(t.x), Float(t.y), Float(t.z), 1)
        return matriz
    }
}

extension Vetor3 {
    /// Vetor do Core vira um SIMD3 (float).
    var simd: SIMD3<Float> { SIMD3<Float>(Float(x), Float(y), Float(z)) }
}