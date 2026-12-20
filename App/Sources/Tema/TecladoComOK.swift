import SwiftUI
import UIKit

extension View {
    /// O teclado numérico não tem "Enter": põe um "OK" na barra acima dele
    /// para a pessoa conseguir fechar o teclado depois de digitar o peso.
    /// Use uma vez por tela (na view de fora), senão o botão aparece repetido.
    func tecladoComOK() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("OK") { fecharTeclado() }
                    .fontWeight(.semibold)
            }
        }
    }
}

/// Fecha o teclado, esteja ele aberto em qualquer campo.
func fecharTeclado() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                    to: nil, from: nil, for: nil)
}
