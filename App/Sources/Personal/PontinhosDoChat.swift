import SwiftUI

/// Três pontinhos que pulsam enquanto a primeira palavra da resposta não chega.
struct PontinhosDoChat: View {
    /// Um ponto por vez: o pulso começa um pouco depois do anterior.
    private static let passos = 3
    private static let duracao: Double = 0.55
    private static let atraso: Double = 0.18

    @State private var pulso = false

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<Self.passos, id: \.self) { indice in
                Circle()
                    .fill(Tema.ouroClaro)
                    .frame(width: 7, height: 7)
                    .opacity(pulso ? 1 : 0.25)
                    .animation(pulsoAnimado(atrasado: Double(indice)), value: pulso)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(Tema.cartao, in: RoundedRectangle(cornerRadius: Tema.canto, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Tema.canto, style: .continuous)
            .stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
        .onAppear { pulso = true }
    }

    /// Pulso sem fim, cada ponto começando um pouco depois do anterior.
    private func pulsoAnimado(atrasado: Double) -> Animation {
        return .easeInOut(duration: Self.duracao)
            .repeatForever(autoreverses: true)
            .delay(atrasado)
    }
}