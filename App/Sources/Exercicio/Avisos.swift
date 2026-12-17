import AudioToolbox
import UIKit

/// O "bingue" do fim do descanso: vibração `.success` e um som curto, cada um
/// só se ligado em Ajustes.
enum AvisosDeDescanso {
    /// Som curto do sistema (o clique do bloqueio). Não há arquivo no bundle;
    /// trocar por um `SystemSoundID` próprio é só mudar esta constante.
    private static let somCurto: SystemSoundID = 1057

    static func fimDoDescanso(vibrar: Bool, tocar: Bool) {
        if vibrar {
            let gerador = UINotificationFeedbackGenerator()
            gerador.prepare()
            gerador.notificationOccurred(.success)
        }
        if tocar {
            AudioServicesPlaySystemSound(somCurto)
        }
    }
}