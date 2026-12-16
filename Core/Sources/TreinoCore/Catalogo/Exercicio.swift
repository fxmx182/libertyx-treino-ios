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

/// Um exercício do catálogo: descrição + animação do avatar.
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
    public var animacao: Animacao
}