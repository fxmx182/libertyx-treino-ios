import SwiftUI
import TreinoCore

/// Cor e SF Symbol de cada cartão de grupo. Tons quentes e frios que casam com
/// o ouro; um símbolo por cartão (todos existem no iOS 17).
///
/// `corDoGrupo` leva o sufixo porque `cor(_:)` já é a função global do hex: com o
/// mesmo nome a chamada de dentro virava recursão (Int → GrupoDoApp).
enum GrupoVisual {
    static func corDoGrupo(_ grupo: GrupoDoApp) -> Color {
        switch grupo {
        case .peito: return cor(0xE0603F)         // terracota
        case .costas: return cor(0x2E9AB0)        // petróleo
        case .ombros: return cor(0x6C9BE0)        // azul
        case .biceps: return cor(0xC85B94)        // magenta
        case .triceps: return cor(0xE8823C)       // laranja
        case .pernas: return cor(0x3FA97F)        // verde
        case .gluteos: return cor(0xD14E63)       // rosa
        case .panturrilhas: return cor(0x93A94E)  // oliva
        case .abdomen: return cor(0x6E86E8)       // índigo
        case .bracos: return cor(0xA56FE0)        // roxo
        case .corpoInteiro: return cor(0xE8C55A)  // ouro claro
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