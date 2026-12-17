import SwiftUI

/// O cartão do app: `Tema.cartao`, canto 24 `.continuous`, borda de 0,5 pt da
/// linha fina e nenhum peso de sombra. É o container de quase tudo nas telas.
struct CartaoLX<Conteudo: View>: View {
    /// Elevado (`Tema.cartaoElevado`) para o que fica por cima.
    var elevado = false
    /// O canto miúdo (14) em cartões pequenos de dentro de outro cartão.
    var pequeno = false
    @ViewBuilder var conteudo: () -> Conteudo

    private var canto: CGFloat { pequeno ? Tema.cantoPequeno : Tema.canto }

    var body: some View {
        conteudo()
            .background(elevado ? Tema.cartaoElevado : Tema.cartao,
                        in: RoundedRectangle(cornerRadius: canto, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: canto, style: .continuous)
                .stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
    }
}

extension View {
    /// Cartão comum: fundo `Tema.cartao` + linha fina.
    func cartaoLX() -> some View {
        modifier(FundoDeCartao(cartao: Tema.cartao,
                               canto: Tema.canto, traco: Tema.tracoBorda))
    }

    /// Cartão elevado: um degrau acima do cartão comum.
    func cartaoElevadoLX() -> some View {
        modifier(FundoDeCartao(cartao: Tema.cartaoElevado,
                               canto: Tema.canto, traco: Tema.tracoBorda))
    }

    /// Cartão pequeno (dentro de outro cartão): canto 14.
    func cartaozinho() -> some View {
        modifier(FundoDeCartao(cartao: Tema.cartao, canto: Tema.cantoPequeno,
                               traco: Tema.tracoBorda))
    }
}

private struct FundoDeCartao: ViewModifier {
    let cartao: Color
    let canto: CGFloat
    let traco: CGFloat

    func body(content: Content) -> some View {
        content
            .background(cartao, in: RoundedRectangle(cornerRadius: canto, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: canto, style: .continuous)
                .stroke(Tema.linhaFina, lineWidth: traco))
    }
}

/// O cartão que responde ao toque: encolhe a 0,97 na mola do app e dá um toque
/// leve. É o estilo dos cartões que abrem alguma coisa (grupo, exercício).
struct CartaoTocavel: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Tema.escalaAoApertar : 1)
            .animation(Tema.mola, value: configuration.isPressed)
            .sensoryFeedback(.selection, trigger: configuration.isPressed)
    }
}

/// A linha de dentro de uma seção: separada pela linha fina, sem cartão.
struct LinhaDeLista: View {
    let titulo: String
    var valor: String?
    var simbolo: String?

    var body: some View {
        HStack(spacing: 12) {
            if let simbolo {
                QuadradoDeIcone(simbolo: simbolo, cor: Tema.textoSecundario, lado: 28, fonte: 13)
            }
            Text(titulo)
                .font(.subheadline)
                .foregroundStyle(Tema.texto)
            Spacer(minLength: 8)
            if let valor {
                Text(valor)
                    .font(.subheadline)
                    .foregroundStyle(Tema.textoSecundario)
                    .numero()
            }
        }
        .padding(.vertical, 12)
    }
}