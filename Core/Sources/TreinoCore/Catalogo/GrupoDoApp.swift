import Foundation

/// Os cartões que o app mostra na tela inicial: agrupa os `GrupoMuscular` do
/// Core em cartões de treino ("Pernas" junta quadríceps, posteriores e
/// adutores/abdutores; "Abdômen" junta abdômen, oblíquos e lombar).
///
/// `corpoInteiro` não tem `GrupoMuscular`: é a lista fixa de `idsDeCorpoInteiro`
/// (os cardio e os de corpo inteiro), e esses exercícios saem dos outros cartões
/// do app.
public enum GrupoDoApp: String, CaseIterable, Codable, Identifiable {
    case peito, costas, ombros, biceps, triceps
    case pernas, gluteos, panturrilhas, abdomen, bracos, corpoInteiro

    public var id: String { rawValue }

    public var nome: String {
        switch self {
        case .peito: return "Peito"
        case .costas: return "Costas"
        case .ombros: return "Ombros"
        case .biceps: return "Bíceps"
        case .triceps: return "Tríceps"
        case .pernas: return "Pernas"
        case .gluteos: return "Glúteos"
        case .panturrilhas: return "Panturrilhas"
        case .abdomen: return "Abdômen"
        case .bracos: return "Antebraço/Trapézio"
        case .corpoInteiro: return "Corpo inteiro"
        }
    }

    /// Os músculos que caem neste cartão; vazio em `corpoInteiro`.
    public var gruposMusculares: [GrupoMuscular] {
        switch self {
        case .peito: return [.peito]
        case .costas: return [.costas]
        case .ombros: return [.ombros]
        case .biceps: return [.biceps]
        case .triceps: return [.triceps]
        case .pernas: return [.quadriceps, .posteriores, .adutores, .abdutores]
        case .gluteos: return [.gluteos]
        case .panturrilhas: return [.panturrilhas]
        case .abdomen: return [.abdomen, .obliquos, .lombar]
        case .bracos: return [.antebraco, .trapezio]
        case .corpoInteiro: return []
        }
    }

    /// Os cardio e de corpo inteiro: ficam só no cartão "Corpo inteiro".
    public static let idsDeCorpoInteiro: [String] = [
        "burpee", "polichinelo", "corda-naval", "mountain-climber", "kettlebell-swing",
        "pular-corda", "remo-ergometro", "bicicleta-ergometrica", "esteira", "eliptico",
        "escada", "thruster", "power-clean", "wall-ball", "empurrar-treno",
        "bicicleta-de-ar", "esqui-ergometro",
    ]

    /// Cartão do exercício: os de corpo inteiro primeiro (saem dos outros
    /// cartões), senão o primeiro músculo primário que tiver cartão. `nil` só se
    /// o exercício não tiver primário conhecido.
    public static func grupoDo(_ exercicio: Exercicio) -> GrupoDoApp? {
        if idsDeCorpoInteiro.contains(exercicio.id) { return .corpoInteiro }
        for musculo in exercicio.musculosPrimarios {
            if let grupo = grupoDo(musculo: musculo) { return grupo }
        }
        return nil
    }

    public static func grupoDo(musculo: GrupoMuscular) -> GrupoDoApp? {
        return allCases.first { $0.gruposMusculares.contains(musculo) }
    }
}

public extension Catalogo {
    /// Os exercícios de um cartão (corpo inteiro pela lista de ids, os outros
    /// pelo primeiro músculo primário).
    func exerciciosDo(grupo: GrupoDoApp) -> [Exercicio] {
        return exercicios.filter { GrupoDoApp.grupoDo($0) == grupo }
    }

    /// Quantos exercícios cada cartão tem, na ordem de `GrupoDoApp.allCases`.
    func contagemPorGrupo() -> [(grupo: GrupoDoApp, total: Int)] {
        return GrupoDoApp.allCases.map { (grupo: $0, total: exerciciosDo(grupo: $0).count) }
    }
}