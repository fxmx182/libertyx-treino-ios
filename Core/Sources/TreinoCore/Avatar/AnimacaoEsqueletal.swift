import Foundation

/// Animacao do humano exportada na 007h: `fps`, `quadros` e `ossos[]` com a
/// transformacao LOCAL de cada osso (relativa ao pai, no espaco do `.dae`),
/// quadro a quadro em `t[]` (translacao) e `q[]` (quaternion [w, x, y, z]).
/// Só entra no JSON o osso que muda em relacao ao repouso do modelo; o osso
/// `constante` tem a mesma transformacao em todos os quadros (guarda 1 so).
public struct AnimacaoEsqueletal: Decodable {
    public let fps: Int
    public let quadros: Int
    public let ossos: [Osso]

    public struct Osso: Decodable, Equatable {
        public let nome: String
        public let id: String
        public let constante: Bool
        public let t: [Vetor3]
        public let q: [Quaternio]
    }

    /// Um osso animado num instante: translacao + quaternion locais.
    public typealias Transformacao = (t: Vetor3, q: Quaternio)

    /// Duracao de UMA repeticao, em segundos.
    public var duracao: Double {
        guard fps > 0 else { return 0 }
        return Double(quadros) / Double(fps)
    }

    /// Transformacoes de todos os ossos no tempo (em segundos, em laco).
    /// Quadro = tempo x fps, em modulo `quadros`; interpola entre o quadro de
    /// baixo e o de cima (lerp na translacao, slerp pelo caminho curto). O osso
    /// `constante` devolve sempre o unico quadro guardado. A chave e o `id`.
    public func transformacoes(em tempo: Double) -> [String: Transformacao] {
        guard quadros > 0, fps > 0, duracao > 0 else { return [:] }
        var resto = tempo.truncatingRemainder(dividingBy: duracao)
        if resto < 0 { resto += duracao }
        let bruto = resto * Double(fps)
        let indiceBaixo = Int(bruto) % quadros
        let indiceCima = (indiceBaixo + 1) % quadros
        let fracao = bruto - bruto.rounded(.down)

        var saida: [String: Transformacao] = [:]
        for osso in ossos {
            if osso.constante {
                saida[osso.id] = (osso.t[0], osso.q[0])
                continue
            }
            let a: Transformacao = (osso.t[indiceBaixo], osso.q[indiceBaixo])
            let b: Transformacao = (osso.t[indiceCima], osso.q[indiceCima])
            let translacao = a.t + (b.t - a.t) * fracao
            let giro = Quaternio.slerp(a.q, b.q, fracao)
            saida[osso.id] = (translacao, giro)
        }
        return saida
    }
}