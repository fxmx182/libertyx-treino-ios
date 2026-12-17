import SwiftUI

/// O quadradinho de ícone do app: cor de fundo, símbolo em cima, canto 12.
/// É o ícone dos cartões de grupo, das linhas de exercício e das listas de
/// Ajustes e Perfil.
struct QuadradoDeIcone: View {
    let simbolo: String
    let cor: Color
    var lado: CGFloat = 40
    var fonte: CGFloat = 18
    /// A cor de fundo em vez da cor do símbolo (o Ajustes usa ícone branco).
    var fundoSobrio = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(cor.opacity(fundoSobrio ? 0.9 : 0.16))
            Image(systemName: simbolo)
                .font(.system(size: fonte, weight: .semibold))
                .foregroundStyle(fundoSobrio ? Tema.sobreOuro : cor)
        }
        .frame(width: lado, height: lado)
        .accessibilityHidden(true)
    }
}

/// O símbolo enorme e quase transparente que sai pelo canto do cartão de grupo
/// (opacidade 0,05, ~90 pt): a marca do cartão, não um ícone de conteúdo.
/// Quem usa desloca para fora do canto (`offset`) — o cartão recorta o resto.
struct SimboloDeMarca: View {
    let simbolo: String

    var body: some View {
        Image(systemName: simbolo)
            .font(.system(size: 90, weight: .bold))
            .foregroundStyle(Tema.texto.opacity(0.05))
            .allowsHitTesting(false)
    }
}