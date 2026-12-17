import SwiftUI

/// Botão principal: cápsula com o degradê de ouro, brilho leve no topo, escala
/// 0,96 ao apertar e retorno tátil.
struct BotaoOuro: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Tema.sobreOuro)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Tema.degradeOuro, in: Capsule())
            .overlay(Capsule().stroke(Tema.ouroClaro.opacity(0.5), lineWidth: 1))
            .overlay(brilho)
            .shadow(color: Tema.ouro.opacity(0.3), radius: 14, y: 6)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
            .sensoryFeedback(.impact, trigger: configuration.isPressed)
    }

    /// Brilho suave no topo da cápsula.
    private var brilho: some View {
        Capsule().fill(LinearGradient(colors: [.white.opacity(0.22), .clear],
                                      startPoint: .top, endPoint: .center))
    }
}

/// O botão principal quando ele é secundário: mesmo tamanho do `BotaoOuro`,
/// fundo translúcido e borda de ouro (o descanso usa este estilo).
struct BotaoDeContorno: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Tema.ouroClaro)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.08), in: Capsule())
            .overlay(Capsule().stroke(Tema.ouro.opacity(0.35), lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Cartão da tela: superfície escura, borda de ouro a 15 %, canto 20 e sombra.
private struct Cartao: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Tema.superficie,
                        in: RoundedRectangle(cornerRadius: Tema.canto, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Tema.canto, style: .continuous)
                .stroke(Tema.borda, lineWidth: 1))
            .shadow(color: Tema.sombra, radius: 10, y: 5)
    }
}

/// Cartão de ouro: o "Hoje" da tela inicial (texto marrom escuro).
private struct CartaoDeOuro: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(Tema.sobreOuro)
            .background(Tema.degradeOuro,
                        in: RoundedRectangle(cornerRadius: Tema.canto, style: .continuous))
            .shadow(color: Tema.ouro.opacity(0.28), radius: 16, y: 7)
    }
}

extension View {
    /// Cartão escuro comum (grupos, linhas do histórico, seções do detalhe).
    func cartao() -> some View { modifier(Cartao()) }

    /// Cartão de ouro: conteúdo em marrom escuro sobre o degradê do ícone.
    func cartaoDeOuro() -> some View { modifier(CartaoDeOuro()) }
}

/// Chip rolável (filtro por equipamento): cápsula, ouro quando selecionado.
struct Chip: View {
    let titulo: String
    let selecionado: Bool
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text(titulo)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(selecionado ? Tema.sobreOuro : Tema.textoSecundario)
                .padding(.vertical, 7)
                .padding(.horizontal, 13)
                .background(fundo())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: selecionado)
    }

    /// Cápsula translúcida sempre; por cima, o ouro quando selecionado.
    @ViewBuilder
    private func fundo() -> some View {
        ZStack {
            Capsule().fill(Color.white.opacity(0.06))
            if selecionado { Capsule().fill(Tema.degradeOuro) }
        }
    }
}