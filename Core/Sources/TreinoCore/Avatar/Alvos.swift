import Foundation

/// Referencial de um alvo de mao.
/// - `.mundo`: coordenadas do mundo DEPOIS da ancora (chao em y=0).
/// - `.tronco`: relativo ao ponto `peito`, nos eixos do peito (gira com o tronco).
public enum Referencial: String, Codable { case mundo, tronco }

/// Alvo para onde uma mao (maoE/maoD) deve ir, resolvido por cinematica inversa.
public struct AlvoMao: Codable, Equatable {
    /// Onde a mao tem de ficar (no referencial indicado).
    public var posicao: Vetor3
    /// `.mundo` (padrao) ou `.tronco`.
    public var referencial: Referencial
    /// Direcao para onde o cotovelo aponta, no referencial do TRONCO.
    /// Padrao quando ausente: `[±1, -1, -0.3]` (+ x no E, - x no D).
    public var cotovelo: Vetor3?

    public init(posicao: Vetor3, referencial: Referencial = .mundo, cotovelo: Vetor3? = nil) {
        self.posicao = posicao
        self.referencial = referencial
        self.cotovelo = cotovelo
    }

    private enum Chaves: String, CodingKey { case posicao, referencial, cotovelo }

    /// `referencial` ausente = `.mundo` (padrao).
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Chaves.self)
        posicao = try c.decode(Vetor3.self, forKey: .posicao)
        referencial = try c.decodeIfPresent(Referencial.self, forKey: .referencial) ?? .mundo
        cotovelo = try c.decodeIfPresent(Vetor3.self, forKey: .cotovelo)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Chaves.self)
        try c.encode(posicao, forKey: .posicao)
        try c.encode(referencial, forKey: .referencial)
        try c.encodeIfPresent(cotovelo, forKey: .cotovelo)
    }
}

extension AlvoMao {
    /// Direcao do cotovelo no referencial do tronco, com o padrao por lado.
    func direcaoCotovelo(ladoE: Bool) -> Vetor3 {
        cotovelo ?? Vetor3(ladoE ? 1 : -1, -1, -0.3)
    }

    /// Copia o alvo trocando o sinal de x (posicao e cotovelo). Usado no espelho.
    func espelhado() -> AlvoMao {
        AlvoMao(posicao: Vetor3(-posicao.x, posicao.y, posicao.z),
                referencial: referencial,
                cotovelo: cotovelo.map { Vetor3(-$0.x, $0.y, $0.z) })
    }
}

extension QuadroAnimacao {
    /// Aplica o espelhamento aos alvos: se so existe um lado, o outro e o
    /// espelho (x trocado de sinal). Sem espelhar, usa o que vier.
    func alvosEspelhados(espelhar: Bool) -> [Ponto: AlvoMao] {
        guard var alvos = alvos else { return [:] }
        if espelhar {
            if let e = alvos[.maoE], alvos[.maoD] == nil { alvos[.maoD] = e.espelhado() }
            if let d = alvos[.maoD], alvos[.maoE] == nil { alvos[.maoE] = d.espelhado() }
        }
        return alvos
    }

    /// Converte o dicionario bruto ["maoE": {...}] e valida as chaves.
    static func converterAlvos(_ brutas: [String: AlvoMao], no caminho: [CodingKey]) throws -> [Ponto: AlvoMao]? {
        if brutas.isEmpty { return nil }
        var resultado: [Ponto: AlvoMao] = [:]
        for (nome, alvo) in brutas {
            guard let ponto = Ponto(rawValue: nome), ponto == .maoE || ponto == .maoD else {
                throw DecodingError.dataCorrupted(DecodingError.Context(
                    codingPath: caminho, debugDescription: "alvo invalido no JSON: \"\(nome)\" (so maoE e maoD)"))
            }
            resultado[ponto] = alvo
        }
        return resultado
    }
}