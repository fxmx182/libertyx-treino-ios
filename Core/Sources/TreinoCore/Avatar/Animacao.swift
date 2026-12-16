import Foundation

/// Âncora de uma animação: onde o corpo fica preso no mundo.
public enum Ancora: String, Codable { case pes, maos, livre }

/// Um quadro-chave da animação: fração da repetição (0...1) com os ângulos.
public struct QuadroAnimacao: Codable, Equatable {
    public var t: Double
    public var raizPosicao: Vetor3?          // só usada com âncora .livre
    public var raizRotacao: Angulos?
    public var articulacoes: [Ponto: Angulos]
    /// Dobradica de quadril (graus): soma na flexao da raiz e das coxas. Ausente = 0.
    public var dobradica: Double?
    /// Alvos para as maos (cinematica inversa). So maoE e maoD; ausente = sem alvos.
    public var alvos: [Ponto: AlvoMao]?

    public init(t: Double, raizPosicao: Vetor3? = nil, raizRotacao: Angulos? = nil,
                articulacoes: [Ponto: Angulos] = [:], dobradica: Double? = nil,
                alvos: [Ponto: AlvoMao]? = nil) {
        self.t = t
        self.raizPosicao = raizPosicao
        self.raizRotacao = raizRotacao
        self.articulacoes = articulacoes
        self.dobradica = dobradica
        self.alvos = alvos
    }

    private enum Chaves: String, CodingKey {
        case t, raizPosicao, raizRotacao, articulacoes, dobradica, alvos
    }

    /// Chave desconhecida em articulacoes (ex. "joelhE") falha ao decodificar.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Chaves.self)
        t = try container.decode(Double.self, forKey: .t)
        raizPosicao = try container.decodeIfPresent(Vetor3.self, forKey: .raizPosicao)
        raizRotacao = try container.decodeIfPresent(Angulos.self, forKey: .raizRotacao)
        let brutas = try container.decodeIfPresent([String: Angulos].self, forKey: .articulacoes) ?? [:]
        articulacoes = try QuadroAnimacao.converter(brutas, no: decoder.codingPath)
        dobradica = try container.decodeIfPresent(Double.self, forKey: .dobradica)
        let alvosBrutos = try container.decodeIfPresent([String: AlvoMao].self, forKey: .alvos)
        alvos = try alvosBrutos.flatMap { try QuadroAnimacao.converterAlvos($0, no: decoder.codingPath) }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Chaves.self)
        try container.encode(t, forKey: .t)
        try container.encodeIfPresent(raizPosicao, forKey: .raizPosicao)
        try container.encodeIfPresent(raizRotacao, forKey: .raizRotacao)
        try container.encode(Dictionary(uniqueKeysWithValues: articulacoes.map { ($0.key.rawValue, $0.value) }), forKey: .articulacoes)
        try container.encodeIfPresent(dobradica, forKey: .dobradica)
        if let alvos {
            try container.encode(Dictionary(uniqueKeysWithValues: alvos.map { ($0.key.rawValue, $0.value) }), forKey: .alvos)
        }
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
///
/// Convenção do `banco`: `posicao` é o CENTRO DO TAMPO, que fica em cima
/// (a caixa desce do tampo até o chão, y = 0). Quem desenha — o app e a
/// prévia — tem de usar a mesma convenção: tampo em `posicao.y`, pés no chão.
public struct ObjetoCena: Codable, Equatable {
    public var tipo: TipoObjeto
    public var presoEm: [Ponto]?
    /// Para o banco: centro do tampo (em cima). Para os demais: posição fixa.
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

    /// Trecho da repetição que contém o tempo: quadros a/b e fração u.
    /// O último quadro fecha o loop voltando ao primeiro.
    func trecho(em tempo: Double) -> (a: QuadroAnimacao, b: QuadroAnimacao, u: Double) {
        var resto = tempo.truncatingRemainder(dividingBy: duracao)
        if resto < 0 { resto += duracao }
        let f = resto / duracao
        var i = 0
        while i + 1 < quadros.count && quadros[i + 1].t <= f { i += 1 }
        let a = quadros[i]
        let b = i + 1 < quadros.count ? quadros[i + 1] : quadros[0]
        let fim = i + 1 < quadros.count ? b.t : 1
        // De Volta ao primeiro quadro o trecho vai de t_ultimo ate 1: o
        // denominador e fim - a.t, nunca b.t (que e 0 nesse trecho).
        let u = fim > a.t ? (f - a.t) / (fim - a.t) : 0
        return (a, b, min(max(u, 0), 1))
    }

    /// Pose interpolada no tempo (em segundos, com loop, também negativo).
    /// `raizPadrao` = altura do quadril do corpo (o Core pede a do corpo de hoje).
    public func pose(em tempo: Double, raizPadrao: Vetor3 = Vetor3(0, 0.95, 0)) -> Pose {
        guard !quadros.isEmpty, duracao > 0 else { return Pose(raizPosicao: raizPadrao) }
        let t = trecho(em: tempo)
        return interpolar(entre: t.a, e: t.b, u: t.u, raizPadrao: raizPadrao)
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