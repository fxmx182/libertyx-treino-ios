import SwiftUI

/// Os três botões circulares de vidro abaixo do anel no descanso: −15, Pular e
/// +15 (o do meio é o maior, com o contorno de ouro).
struct BotoesDeDescanso: View {
    let acaoMenos: () -> Void
    let acaoPular: () -> Void
    let acaoMais: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Botao(rotulo: "−15", rotuloDeAcessibilidade: "Menos 15 segundos", acao: acaoMenos)
            Botao(rotulo: "Pular", rotuloDeAcessibilidade: "Pular o descanso",
                  destaque: true, acao: acaoPular)
            Botao(rotulo: "+15", rotuloDeAcessibilidade: "Mais 15 segundos", acao: acaoMais)
        }
    }

    private struct Botao: View {
        let rotulo: String
        let rotuloDeAcessibilidade: String
        var destaque = false
        let acao: () -> Void

        var body: some View {
            Button(action: acao) {
                Text(rotulo).lineLimit(1)
            }
            .buttonStyle(BotaoCircularDeVidro(destaque: destaque))
            .accessibilityLabel(rotuloDeAcessibilidade)
        }
    }
}