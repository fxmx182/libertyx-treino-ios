import Foundation

public enum GrupoMuscular: String, Codable, CaseIterable {
    case peito, costas, ombros, biceps, triceps, antebraco, abdomen, obliquos
    case lombar, trapezio, quadriceps, posteriores, gluteos, panturrilhas, adutores, abdutores

    public var nome: String {
        switch self {
        case .peito: return "Peito"
        case .costas: return "Costas"
        case .ombros: return "Ombros"
        case .biceps: return "Bíceps"
        case .triceps: return "Tríceps"
        case .antebraco: return "Antebraço"
        case .abdomen: return "Abdômen"
        case .obliquos: return "Oblíquos"
        case .lombar: return "Lombar"
        case .trapezio: return "Trapézio"
        case .quadriceps: return "Quadríceps"
        case .posteriores: return "Posteriores de coxa"
        case .gluteos: return "Glúteos"
        case .panturrilhas: return "Panturrilhas"
        case .adutores: return "Adutores"
        case .abdutores: return "Abdutores"
        }
    }
}

public enum Equipamento: String, Codable, CaseIterable {
    case barra, halter, maquina, polia, pesoCorporal, kettlebell, elastico, barraFixa, banco

    public var nome: String {
        switch self {
        case .barra: return "Barra"
        case .halter: return "Halter"
        case .maquina: return "Máquina"
        case .polia: return "Polia"
        case .pesoCorporal: return "Peso do corpo"
        case .kettlebell: return "Kettlebell"
        case .elastico: return "Elástico"
        case .barraFixa: return "Barra fixa"
        case .banco: return "Banco"
        }
    }
}

public enum Nivel: String, Codable, CaseIterable { case iniciante, intermediario, avancado }

/// Como contar a "repetição": em número (força) ou em segundos (tempo, ex. prancha).
public enum TipoDeExercicio: String, Codable, CaseIterable {
    case forca
    case tempo

    public var nome: String {
        switch self {
        case .forca: return "Força"
        case .tempo: return "Tempo"
        }
    }
}

/// Um exercício do catálogo: descrição e, se houver, a animação do avatar.
///
/// Os campos novos (`animacao`, `seriesPadrao`, `repeticoes`, `tipo`) podem faltar
/// no JSON: `init(from:)` aplica os padrões (3 séries, "10–12", `.forca`).
public struct Exercicio: Codable, Identifiable, Equatable {
    public var id: String
    public var nome: String
    public var musculosPrimarios: [GrupoMuscular]
    public var musculosSecundarios: [GrupoMuscular]
    public var equipamentos: [Equipamento]
    public var nivel: Nivel
    public var execucao: [String]
    public var dicas: [String]
    public var errosComuns: [String]
    public var respiracao: String
    public var animacao: Animacao?
    /// Quantas séries o app sugere por padrão.
    public var seriesPadrao: Int
    /// Faixa sugerida: `"8–12"` (força) ou `"30–45 s"` (tempo).
    public var repeticoes: String
    public var tipo: TipoDeExercicio
    /// Id do vídeo no YouTube (ver `VideoDoExercicio.swift`).
    public var video: String?

    public init(id: String, nome: String, musculosPrimarios: [GrupoMuscular],
                musculosSecundarios: [GrupoMuscular], equipamentos: [Equipamento],
                nivel: Nivel, execucao: [String], dicas: [String], errosComuns: [String],
                respiracao: String, animacao: Animacao? = nil, seriesPadrao: Int = 3,
                repeticoes: String = "10–12", tipo: TipoDeExercicio = .forca,
                video: String? = nil) {
        self.id = id
        self.nome = nome
        self.musculosPrimarios = musculosPrimarios
        self.musculosSecundarios = musculosSecundarios
        self.equipamentos = equipamentos
        self.nivel = nivel
        self.execucao = execucao
        self.dicas = dicas
        self.errosComuns = errosComuns
        self.respiracao = respiracao
        self.animacao = animacao
        self.seriesPadrao = seriesPadrao
        self.repeticoes = repeticoes
        self.tipo = tipo
        self.video = video
    }

    public init(from decoder: Decoder) throws {
        let chaves = try decoder.container(keyedBy: CodingKeys.self)
        id = try chaves.decode(String.self, forKey: .id)
        nome = try chaves.decode(String.self, forKey: .nome)
        musculosPrimarios = try chaves.decode([GrupoMuscular].self, forKey: .musculosPrimarios)
        musculosSecundarios = try chaves.decode([GrupoMuscular].self, forKey: .musculosSecundarios)
        equipamentos = try chaves.decode([Equipamento].self, forKey: .equipamentos)
        nivel = try chaves.decode(Nivel.self, forKey: .nivel)
        execucao = try chaves.decode([String].self, forKey: .execucao)
        dicas = try chaves.decode([String].self, forKey: .dicas)
        errosComuns = try chaves.decode([String].self, forKey: .errosComuns)
        respiracao = try chaves.decode(String.self, forKey: .respiracao)
        animacao = try chaves.decodeIfPresent(Animacao.self, forKey: .animacao)
        seriesPadrao = try chaves.decodeIfPresent(Int.self, forKey: .seriesPadrao) ?? 3
        repeticoes = try chaves.decodeIfPresent(String.self, forKey: .repeticoes) ?? "10–12"
        tipo = try chaves.decodeIfPresent(TipoDeExercicio.self, forKey: .tipo) ?? .forca
        video = try chaves.decodeIfPresent(String.self, forKey: .video)
    }
}