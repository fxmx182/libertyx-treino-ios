import SwiftUI

/// Os três botões redondos abaixo do anel no descanso: −15, Pular e +15.
struct BotoesDeDescanso: View {
    let acaoMenos: () -> Void
    let acaoPular: () -> Void
    let acaoMais: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            BotaoRedondo(rotulo: "−15", rotuloDeAcessibilidade: "Menos 15 segundos") { acaoMenos() }
            BotaoRedondo(rotulo: "Pular", rotuloDeAcessibilidade: "Pular o descanso", destaque: true) {
                acaoPular()
            }
            BotaoRedondo(rotulo: "+15", rotuloDeAcessibilidade: "Mais 15 segundos") { acaoMais() }
        }
    }
}

/// Cápsula escura com borda de ouro; a do meio ("Pular") é de ouro cheio.
private struct BotaoRedondo: View {
    let rotulo: String
    let rotuloDeAcessibilidade: String
    var destaque = false
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text(rotulo).lineLimit(1)
        }
        .buttonStyle(BotaoDeDescansoStyle(destaque: destaque))
        .accessibilityLabel(rotuloDeAcessibilidade)
    }
}

private struct BotaoDeDescansoStyle: ButtonStyle {
    let destaque: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(destaque ? Tema.sobreOuro : Tema.ouroClaro)
            .padding(.vertical, 10)
            .padding(.horizontal, destaque ? 22 : 16)
            .background(fundo)
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
            .sensoryFeedback(.selection, trigger: configuration.isPressed)
    }

    @ViewBuilder
    private var fundo: some View {
        if destaque {
            Capsule().fill(Tema.degradeOuro)
        } else {
            Capsule().fill(Color.white.opacity(0.08))
                .overlay(Capsule().stroke(Tema.ouro.opacity(0.25), lineWidth: 1))
        }
    }
}