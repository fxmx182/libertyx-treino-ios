import SwiftUI

/// O anel de progresso do app: trilho branco 6 % e, por cima, o avanço em ouro.
/// É o anel da tela do exercício (280 pt) e o da medalha do "Realizado".
///
/// `fracao` é 0...1; `nil` desenha só o trilho. O conteúdo do meio (o texto da
/// série, o timer) vem por `conteudo`.
struct AnelLX<Conteudo: View>: View {
    var diametro: CGFloat = 280
    var traco: CGFloat = 12
    /// Quanto do anel está preenchido (0...1); `nil` = nada preenchido.
    var fracao: Double?
    /// Ouro (degradê) no avanço; uma cor simples quando o avanço é fraco.
    var avanco: AnyShapeStyle = AnyShapeStyle(Tema.degradeOuro)
    /// Sombra de ouro no avanço (o descanso: raio 12 a 50 %).
    var brilho = false
    /// Pulso quando a série volta do descanso.
    var pulsando = false
    @ViewBuilder var conteudo: () -> Conteudo

    var body: some View {
        ZStack {
            Circle().stroke(Tema.linhaFina, lineWidth: traco)
            if let fracao {
                Circle()
                    .trim(from: 0, to: max(0, min(1, fracao)))
                    .stroke(avanco, style: StrokeStyle(lineWidth: traco, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(color: brilho ? Tema.ouro.opacity(0.5) : .clear,
                            radius: brilho ? 12 : 0)
                    .animation(.linear(duration: 0.25), value: fracao)
            }
            conteudo()
        }
        .frame(width: diametro, height: diametro)
        .scaleEffect(pulsando ? 1.04 : 1)
        .animation(.spring(response: 0.4, dampingFraction: 0.45), value: pulsando)
    }
}