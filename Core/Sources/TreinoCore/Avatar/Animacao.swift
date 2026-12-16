import Foundation

/// Âncora de uma animação: onde o corpo fica preso no mundo.
public enum Ancora: String, Codable { case pes, maos, livre }

/// Um quadro-chave da animação: fração da repetição (0...1) com os ângulos.
public struct QuadroAnimacao: Codable, Equatable {
    public var t: Double
    public var raizPosicao: Vetor3?          // só usada com âncora .livre
    public var raizRotacao: Angulos?
    public var articulacoes: [Ponto: Angulos]

    public init(t: Double, raizPosicao: Vetor3? = nil, raizRotacao: Angulos? = nil, articulacoes: [Ponto: Angulos] = [:]) {
        self.t = t
        self.raizPosicao = raizPosicao
        self.raizRotacao = raizRotacao
        self.articulacoes = articulacoes
    }

    private enum Chaves: String, CodingKey {
        case t, raizPosicao, raizRotacao, articulacoes
    }

    /// Chave desconhecida em articulacoes (ex. "joelhE") falha ao decodificar.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Chaves.self)
        t = try container.decode(Double.self, forKey: .t)
        raizPosicao = try container.decodeIfPresent(Vetor3.self, forKey: .raizPosicao)
        raizRotacao = try container.decodeIfPresent(Angulos.self, forKey: .raizRotacao)
        let brutas = try container.decodeIfPresent([String: Angulos].self, forKey: .articulacoes) ?? [:]
        articulacoes = try QuadroAnimacao.converter(brutas, no: decoder.codingPath)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Chaves.self)
        try container.encode(t, forKey: .t)
        try container.encodeIfPresent(raizPosicao, forKey: .raizPosicao)
        try container.encodeIfPresent(raizRotacao, forKey: .raizRotacao)
        try container.encode(Dictionary(uniqueKeysWithValues: articulacoes.map { ($0.key.rawValue, $0.value) }), forKey: .articulacoes)
    }

    private static func converter(_ brutas: [String: Angulos], no caminho: [CodingKey]) throws -> [Ponto: Angulos] {
        var resultado: [Ponto: Angulos] = [:]
        for (nome, angulos) in brutas {
            guard let ponto = Ponto(rawValue: nome) else {
                throw DecodingError.dataCorrupted(DecodingError.Context(
                    codingPath: caminho, debugDescription: "articulação desconhecida no JSON: \"\(nome)\""))
            }
            if ponto == .quadril {
                throw DecodingError.dataCorrupted(DecodingError.Context(
                    codingPath: caminho, debugDescription: "use raizRotacao em vez da articulação \"quadril\""))
            }
            resultado[ponto] = angulos
        }
        return resultado
    }
}

public enum TipoObjeto: String, Codable, CaseIterable { case barra, halter, kettlebell, banco, barraFixa, puxador }

/// Objeto da cena (barra, halter, banco...): preso em pontos do corpo ou fixo.
public struct ObjetoCena: Codable, Equatable {
    public var tipo: TipoObjeto
    public var presoEm: [Ponto]?
    public var posicao: Vetor3?
    public var tamanho: Vetor3?

    public init(tipo: TipoObjeto, presoEm: [Ponto]? = nil, posicao: Vetor3? = nil, tamanho: Vetor3? = nil) {
        self.tipo = tipo
        self.presoEm = presoEm
        self.posicao = posicao
        self.tamanho = tamanho
    }
}

/// Uma animação = UMA repetição do exercício, em loop, por quadros-chave.
public struct Animacao: Codable, Equatable {
    public var duracao: Double
    public var espelhar: Bool
    public var ancora: Ancora
    public var posicaoAncora: Vetor3?
    public var quadros: [QuadroAnimacao]
    public var objetos: [ObjetoCena]

    public init(duracao: Double, espelhar: Bool = true, ancora: Ancora = .pes,
                posicaoAncora: Vetor3? = nil, quadros: [QuadroAnimacao], objetos: [ObjetoCena] = []) {
        self.duracao = duracao
        self.espelhar = espelhar
        self.ancora = ancora
        self.posicaoAncora = posicaoAncora
        self.quadros = quadros
        self.objetos = objetos
    }

    private enum Chaves: String, CodingKey {
        case duracao, espelhar, ancora, posicaoAncora, quadros, objetos
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Chaves.self)
        duracao = try container.decode(Double.self, forKey: .duracao)
        espelhar = try container.decodeIfPresent(Bool.self, forKey: .espelhar) ?? true
        ancora = try container.decodeIfPresent(Ancora.self, forKey: .ancora) ?? .pes
        posicaoAncora = try container.decodeIfPresent(Vetor3.self, forKey: .posicaoAncora)
        quadros = try container.decode([QuadroAnimacao].self, forKey: .quadros)
        objetos = try container.decodeIfPresent([ObjetoCena].self, forKey: .objetos) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Chaves.self)
        try container.encode(duracao, forKey: .duracao)
        try container.encode(espelhar, forKey: .espelhar)
        try container.encode(ancora, forKey: .ancora)
        try container.encodeIfPresent(posicaoAncora, forKey: .posicaoAncora)
        try container.encode(quadros, forKey: .quadros)
        try container.encode(objetos, forKey: .objetos)
    }

    /// Pose interpolada no tempo (em segundos, com loop, também negativo).
    public func pose(em tempo: Double) -> Pose {
        guard !quadros.isEmpty, duracao > 0 else { return .repouso }
        var resto = tempo.truncatingRemainder(dividingBy: duracao)
        if resto < 0 { resto += duracao }
        let f = resto / duracao

        var i = 0
        while i + 1 < quadros.count && quadros[i + 1].t <= f { i += 1 }
        let a = quadros[i]
        if i + 1 < quadros.count {
            let b = quadros[i + 1]
            let u = b.t > a.t ? (f - a.t) / (b.t - a.t) : 0
            return interpolar(entre: a, e: b, u: min(max(u, 0), 1))
        }
        // O último quadro fecha o loop voltando ao primeiro.
        let u = a.t < 1 ? (f - a.t) / (1 - a.t) : 0
        return interpolar(entre: a, e: quadros[0], u: min(max(u, 0), 1))
    }

    /// Posições 3D de todos os pontos com a âncora aplicada.
    public func posicoes(em tempo: Double, esqueleto: Esqueleto = .padrao) -> [Ponto: Vetor3] {
        var posicoes = esqueleto.posicoes(pose(em: tempo))
        switch ancora {
        case .pes:
            let pes: [Ponto] = [.calcanharE, .calcanharD, .pontaPeE, .pontaPeD]
            let maisBaixo = pes.map { posicoes[$0]!.y }.min() ?? 0
            let meio = (posicoes[.calcanharE]! + posicoes[.calcanharD]!) * 0.5
            let deslocamento = Vetor3(-meio.x, -maisBaixo, -0.05 - meio.z)
            return posicoes.mapValues { $0 + deslocamento }
        case .maos:
            guard let ancoraPonto = posicaoAncora else { return posicoes }
            let meio = (posicoes[.maoE]! + posicoes[.maoD]!) * 0.5
            let deslocamento = ancoraPonto - meio
            return posicoes.mapValues { $0 + deslocamento }
        case .livre:
            return posicoes
        }
    }

    /// Interpola dois quadros com suavização s = u*u*(3 - 2*u).
    private func interpolar(entre a: QuadroAnimacao, e b: QuadroAnimacao, u: Double) -> Pose {
        let s = u * u * (3 - 2 * u)
        let quadroA = espelhar ? espelhado(a.articulacoes) : a.articulacoes
        let quadroB = espelhar ? espelhado(b.articulacoes) : b.articulacoes
        var angulos: [Ponto: Angulos] = [:]
        for ponto in Set(quadroA.keys).union(quadroB.keys) {
            let da = quadroA[ponto] ?? .zero
            let db = quadroB[ponto] ?? .zero
            angulos[ponto] = Angulos(
                da.flexao + (db.flexao - da.flexao) * s,
                da.abducao + (db.abducao - da.abducao) * s,
                da.rotacao + (db.rotacao - da.rotacao) * s)
        }
        let raizPosicao = (a.raizPosicao ?? Vetor3(0, 0.95, 0)) +
            (((b.raizPosicao ?? Vetor3(0, 0.95, 0)) - (a.raizPosicao ?? Vetor3(0, 0.95, 0))) * s)
        let raizRotacao = Angulos(
            (a.raizRotacao?.flexao ?? 0) + ((b.raizRotacao?.flexao ?? 0) - (a.raizRotacao?.flexao ?? 0)) * s,
            (a.raizRotacao?.abducao ?? 0) + ((b.raizRotacao?.abducao ?? 0) - (a.raizRotacao?.abducao ?? 0)) * s,
            (a.raizRotacao?.rotacao ?? 0) + ((b.raizRotacao?.rotacao ?? 0) - (a.raizRotacao?.rotacao ?? 0)) * s)
        return Pose(raizPosicao: raizPosicao, raizRotacao: raizRotacao, angulos: angulos)
    }
}

/// Copia cada articulação E para o D quando o quadro não define o D.
func espelhado(_ articulacoes: [Ponto: Angulos]) -> [Ponto: Angulos] {
    var resultado = articulacoes
    for (ponto, angulos) in articulacoes where ponto.sinalDeLadoE {
        if resultado[ponto.ladoSimetrico] == nil { resultado[ponto.ladoSimetrico] = angulos }
    }
    return resultado
}

extension Ponto {
    /// O mesmo ponto do outro lado (E ↔ D).
    var ladoSimetrico: Ponto {
        switch self {
        case .ombroE: return .ombroD
        case .cotoveloE: return .cotoveloD
        case .punhoE: return .punhoD
        case .maoE: return .maoD
        case .coxaE: return .coxaD
        case .joelhoE: return .joelhoD
        case .tornozeloE: return .tornozeloD
        case .calcanharE: return .calcanharD
        case .pontaPeE: return .pontaPeD
        default: return self
        }
    }
}