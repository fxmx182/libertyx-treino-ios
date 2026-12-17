import SwiftUI

/// As pílulas 1…N com os botões pequenos "−" e "+" ao lado (o total da sessão).
///
/// Feita: ouro cheio com ✓. Atual: contorno de ouro pulsando. Futura: contorno fraco.
struct FileiraDeSeries: View {
    let totalDeSeries: Int
    /// Quantas séries já foram concluídas.
    let seriesFeitas: Int
    /// A série em curso (1-based).
    let serieAtual: Int
    /// Contorno pulsando na série atual.
    let pulsando: Bool
    /// "−" e "+" trocam o total (o Core limita entre as feitas e 20).
    let mudarTotal: (Int) -> Void

    var body: some View {
        HStack(spacing: 10) {
            BotaoDeNumero(rotulo: "−", rotuloDeAcessibilidade: "Uma série a menos") {
                mudarTotal(totalDeSeries - 1)
            }
            RolagemDePildoras(totalDeSeries: totalDeSeries,
                              seriesFeitas: seriesFeitas,
                              serieAtual: serieAtual,
                              pulsando: pulsando)
            BotaoDeNumero(rotulo: "+", rotuloDeAcessibilidade: "Uma série a mais") {
                mudarTotal(totalDeSeries + 1)
            }
        }
    }

    /// Pílulas roláveis: 20 séries não cabem na largura do iPhone.
    private struct RolagemDePildoras: View {
        let totalDeSeries: Int
        let seriesFeitas: Int
        let serieAtual: Int
        let pulsando: Bool

        var body: some View {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1...totalDeSeries, id: \.self) { numero in
                        PildoraDeSerie(numero: numero,
                                       estado: estado(numero),
                                       pulsando: pulsando && numero == serieAtual)
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(maxWidth: .infinity)
        }

        private func estado(_ numero: Int) -> EstadoDaSerie {
            if numero <= seriesFeitas { return .feita }
            if numero == serieAtual { return .atual }
            return .futura
        }
    }
}

/// O botão pequeno "−"/"+" ao lado das pílulas.
private struct BotaoDeNumero: View {
    let rotulo: String
    let rotuloDeAcessibilidade: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Image(systemName: rotulo == "+" ? "plus" : "minus")
                .font(.system(size: 13, weight: .semibold))
        }
        .buttonStyle(BotaoDeIcone())
        .accessibilityLabel(rotuloDeAcessibilidade)
    }
}