import SceneKit
import simd
import TreinoCore

/// Ponte entre os tipos do Core (sem simd, roda no Linux) e o SceneKit.
enum MatrizDoCore {
    /// Matriz local (column-major, como o SceneKit pede em `simdTransform`)
    /// a partir da translacao e do quaternion do Core. O `Quaternio` e
    /// [w, x, y, z] (a mesma ordem do JSON da 007h), mas o `simd_quatf` pede
    /// os eixos com rotulo e a matriz sai de `simd_float4x4(quaternion)`.
    static func local(t: Vetor3, q: Quaternio) -> simd_float4x4 {
        let giro = simd_quatf(ix: Float(q.x), iy: Float(q.y), iz: Float(q.z), r: Float(q.w))
        var matriz = simd_float4x4(giro)
        matriz.columns.3 = SIMD4<Float>(Float(t.x), Float(t.y), Float(t.z), 1)
        return matriz
    }
}

extension Vetor3 {
    /// Vetor do Core vira um SIMD3 (float).
    var simd: SIMD3<Float> { SIMD3<Float>(Float(x), Float(y), Float(z)) }
}