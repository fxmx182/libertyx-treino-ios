import SwiftUI

/// O brilho radial dourado bem fraco atrás dos cabeçalhos (Início e a tela do
/// exercício): raio ~300, opacidade 0,08–0,12. Não responde ao toque.
struct Brilho: View {
    var opacidade: Double = 0.10
    var raio: CGFloat = 300

    var body: some View {
        RadialGradient(colors: [Tema.ouro.opacity(opacidade), Tema.ouro.opacity(0.0)],
                       center: .center, startRadius: 0, endRadius: raio)
            .frame(width: raio * 2, height: raio)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// O brilho do "Exercício realizado": uma explosão radial dourada no fundo.
struct ExplosaoDourada: View {
    var body: some View {
        RadialGradient(colors: [Tema.ouro.opacity(0.22), Tema.ouro.opacity(0.0)],
                       center: .center, startRadius: 10, endRadius: 320)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}