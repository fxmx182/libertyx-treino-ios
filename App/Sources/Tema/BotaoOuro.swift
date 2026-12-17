import SwiftUI

/// O botão principal do app: 60 pt de altura, largura toda, degradê de ouro,
/// texto escuro semibold 18 e `checkmark` na frente. Ouro só aqui (e no anel,
/// na medalha e nas conquistas).
struct BotaoOuro: ButtonStyle {
    var altura: CGFloat = 60

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(Tema.sobreOuro)
            .frame(maxWidth: .infinity)
            .frame(height: altura)
            .background(Tema.degradeOuro, in: RoundedRectangle(cornerRadius: Tema.canto, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Tema.canto, style: .continuous)
                .stroke(Tema.ouroClaro.opacity(0.45), lineWidth: 0.5))
            .shadow(color: Tema.ouro.opacity(0.28), radius: 20, y: 8)
            .scaleEffect(configuration.isPressed ? Tema.escalaAoApertar : 1)
            .animation(Tema.mola, value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .light), trigger: configuration.isPressed)
    }
}

/// O botão de texto: sem caixa, sem caixa alta — só o nome em ouro. ("Mais uma
/// série", "Pular", "Cancelar".)
struct BotaoDeTexto: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Tema.textoSecundario)
            .padding(.vertical, 8)
            .scaleEffect(configuration.isPressed ? Tema.escalaAoApertar : 1)
            .animation(Tema.mola, value: configuration.isPressed)
    }
}

/// O botão secundário em cartão elevado com borda de ouro fraca (o "Pular
/// descanso" e o "Apagar").
struct BotaoDeContorno: ButtonStyle {
    var ouro = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(ouro ? Tema.texto : Tema.textoSecundario)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Tema.cartaoElevado, in: RoundedRectangle(cornerRadius: Tema.cantoPequeno, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Tema.cantoPequeno, style: .continuous)
                .stroke(ouro ? Tema.ouro.opacity(0.35) : Tema.linhaFina, lineWidth: Tema.tracoBorda))
            .scaleEffect(configuration.isPressed ? Tema.escalaAoApertar : 1)
            .animation(Tema.mola, value: configuration.isPressed)
    }
}

/// Os botões circulares de vidro (`.ultraThinMaterial`) do descanso: "−15",
/// "Pular" e "+15". O do meio é o maior.
struct BotaoCircularDeVidro: ButtonStyle {
    var destaque = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: destaque ? 15 : 14, weight: .semibold))
            .foregroundStyle(destaque ? Tema.ouro : Tema.textoSecundario)
            .frame(width: destaque ? 96 : 72, height: 56)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(destaque ? Tema.ouro.opacity(0.4) : Tema.linhaFina,
                                      lineWidth: Tema.tracoBorda))
            .scaleEffect(configuration.isPressed ? Tema.escalaAoApertar : 1)
            .animation(Tema.mola, value: configuration.isPressed)
            .sensoryFeedback(.selection, trigger: configuration.isPressed)
    }
}

/// O botão de ícone redondo do topo da tela (voltar, "Como fazer", "…").
struct BotaoDeIcone: ButtonStyle {
    var destaque = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(destaque ? Tema.ouro : Tema.textoSecundario)
            .frame(width: 40, height: 40)
            .background(Tema.cartao, in: Circle())
            .overlay(Circle().stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
            .scaleEffect(configuration.isPressed ? Tema.escalaAoApertar : 1)
            .animation(Tema.mola, value: configuration.isPressed)
    }
}