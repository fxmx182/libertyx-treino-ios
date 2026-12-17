import Foundation

/// Sexo do aluno. Os valores crus são os que o servidor entende.
public enum SexoDoAluno: String, Codable, CaseIterable, Equatable {
    case masculino
    case feminino
    case outro
}

/// Objetivo do aluno. Os valores crus também vão crus para o servidor.
public enum ObjetivoDoAluno: String, Codable, CaseIterable, Equatable {
    case hipertrofia
    case emagrecimento
    case condicionamento
    case saude
    case forca
}

/// O que a pessoa conta sobre si para o Personal. Tudo opcional: sem nada
/// preenchido o Personal pergunta antes de prescrever.
public struct PerfilDoAluno: Codable, Equatable {
    public var nome: String?
    public var idade: Int?
    public var sexo: SexoDoAluno?
    public var pesoKg: Double?
    public var alturaCm: Double?
    public var objetivo: ObjetivoDoAluno?
    /// O mesmo `Nivel` do catálogo (iniciante, intermediario, avancado).
    public var nivel: Nivel?
    public var diasPorSemana: Int?
    public var restricoes: String?
    public var alimentacao: String?

    public init(nome: String? = nil, idade: Int? = nil, sexo: SexoDoAluno? = nil,
                pesoKg: Double? = nil, alturaCm: Double? = nil, objetivo: ObjetivoDoAluno? = nil,
                nivel: Nivel? = nil, diasPorSemana: Int? = nil, restricoes: String? = nil,
                alimentacao: String? = nil) {
        self.nome = nome
        self.idade = idade
        self.sexo = sexo
        self.pesoKg = pesoKg
        self.alturaCm = alturaCm
        self.objetivo = objetivo
        self.nivel = nivel
        self.diasPorSemana = diasPorSemana
        self.restricoes = restricoes
        self.alimentacao = alimentacao
    }

    /// IMC = peso / altura² (em metros). `nil` sem peso ou sem altura.
    public var imc: Double? {
        guard let peso = pesoKg, peso > 0, let altura = alturaCm, altura > 0 else { return nil }
        let metros = altura / 100
        return peso / (metros * metros)
    }

    /// IMC arredondado para o cartão: 0 casa decimal ("22").
    public var imcArredondado: Int? {
        imc.map { Int($0.rounded()) }
    }

    /// Só o que foi preenchido vai para o JSON (o servidor trata campo que falta
    /// como "não informado").
    public func encode(to codificador: Encoder) throws {
        var container = codificador.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(nome, forKey: .nome)
        try container.encodeIfPresent(idade, forKey: .idade)
        try container.encodeIfPresent(sexo, forKey: .sexo)
        try container.encodeIfPresent(pesoKg, forKey: .pesoKg)
        try container.encodeIfPresent(alturaCm, forKey: .alturaCm)
        try container.encodeIfPresent(objetivo, forKey: .objetivo)
        try container.encodeIfPresent(nivel, forKey: .nivel)
        try container.encodeIfPresent(diasPorSemana, forKey: .diasPorSemana)
        try container.encodeIfPresent(restricoes, forKey: .restricoes)
        try container.encodeIfPresent(alimentacao, forKey: .alimentacao)
    }

    // MARK: - Arquivo

    public func codificar() throws -> Data {
        return try JSONEncoder().encode(self)
    }

    public static func decodificar(_ dados: Data) throws -> PerfilDoAluno {
        return try JSONDecoder().decode(PerfilDoAluno.self, from: dados)
    }
}