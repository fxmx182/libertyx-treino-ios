import SwiftUI
import TreinoCore

/// Cor e SF Symbol de cada cartão de grupo.
///
/// Na tarefa 016 as cores ficaram **dessaturadas** (tons terrosos e frios suaves):
/// o ouro é a única cor de destaque do app, então os grupos só precisam se
/// distinguir no ícone. Nenhuma cor daqui aparece em fundo grande nem em texto.
///
/// `corDoGrupo` leva o sufixo porque `cor(_:)` já é a função global do hex: com o
/// mesmo nome a chamada de dentro virava recursão (Int → GrupoDoApp).
enum GrupoVisual {
    static func corDoGrupo(_ grupo: GrupoDoApp) -> Color {
        switch grupo {
        case .peito: return cor(0xB87A63)         // terracota
        case .costas: return cor(0x6E93A0)        // petróleo
        case .ombros: return cor(0x7C90AE)        // azul
        case .biceps: return cor(0xA97E97)        // rosa
        case .triceps: return cor(0xC09163)       // âmbar
        case .pernas: return cor(0x7CA089)        // verde
        case .gluteos: return cor(0xB08488)       // rosé
        case .panturrilhas: return cor(0x93A07E)  // oliva
        case .abdomen: return cor(0x8391BE)       // índigo
        case .bracos: return cor(0x9186AE)        // roxo
        case .corpoInteiro: return cor(0xC9B184)  // areia
        }
    }

    static func simbolo(_ grupo: GrupoDoApp) -> String {
        switch grupo {
        case .peito: return "figure.strengthtraining.traditional"
        case .costas: return "figure.rower"
        case .ombros: return "figure.arms.open"
        case .biceps: return "dumbbell.fill"
        case .triceps: return "dumbbell"
        case .pernas: return "figure.step.training"
        case .gluteos: return "figure.pilates"
        case .panturrilhas: return "figure.walk"
        case .abdomen: return "figure.core.training"
        case .bracos: return "figure.strengthtraining.functional"
        case .corpoInteiro: return "figure.highintensity.intervaltraining"
        }
    }
}