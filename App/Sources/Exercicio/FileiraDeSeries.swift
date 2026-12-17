import SwiftUI

/// As bolinhas 1…N com os botões pequenos "−" e "+" ao lado (o total da sessão).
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
            RolagemDeBolinhas(totalDeSeries: totalDeSeries,
                              seriesFeitas: seriesFeitas,
                              serieAtual: serieAtual,
                              pulsando: pulsando)
            BotaoDeNumero(rotulo: "+", rotuloDeAcessibilidade: "Uma série a mais") {
                mudarTotal(totalDeSeries + 1)
            }
        }
    }

    /// Bolinhas roláveis: 20 séries não cabem na largura do iPhone.
    private struct RolagemDeBolinhas: View {
        let totalDeSeries: Int
        let seriesFeitas: Int
        let serieAtual: Int
        let pulsando: Bool

        var body: some View {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1...totalDeSeries, id: \.self) { numero in
                        BolinhaDeSerie(numero: numero,
                                       estado: estado(numero),
                                       pulsando: pulsando && numero == serieAtual)
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(maxWidth: .infinity)
        }

        private func estado(_ numero: Int) -> EstadoDaBolinha {
            if numero <= seriesFeitas { return .feita }
            if numero == serieAtual { return .atual }
            return .futura
        }
    }
}

/// Feita, atual ou futura.
enum EstadoDaBolinha: Equatable {
    case feita, atual, futura
}

private struct BolinhaDeSerie: View {
    let numero: Int
    let estado: EstadoDaBolinha
    let pulsando: Bool

    var body: some View {
        ZStack {
            disco
            Circle().stroke(borda, lineWidth: 1.5)
            conteudo
        }
        .frame(width: 32, height: 32)
        .opacity(pulsando ? 1 : 0.85)
        .scaleEffect(pulsando ? 1.12 : 1)
        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulsando)
        .accessibilityLabel(rotuloDeAcessibilidade)
    }

    /// O círculo de trás: o degradê de ouro na feita (o `fill` leva um estilo,
    /// não uma `View`, por isso cada caso desenha o círculo inteiro).
    @ViewBuilder
    private var disco: some View {
        switch estado {
        case .feita: Circle().fill(Tema.degradeOuro)
        case .atual: Circle().fill(Tema.ouro.opacity(0.16))
        case .futura: Circle().fill(Color.white.opacity(0.05))
        }
    }

    private var borda: Color {
        switch estado {
        case .feita: Tema.ouroClaro.opacity(0.6)
        case .atual: Tema.ouro
        case .futura: Tema.ouro.opacity(0.18)
        }
    }

    @ViewBuilder
    private var conteudo: some View {
        if estado == .feita {
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(Tema.sobreOuro)
        } else {
            Text("\(numero)")
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(estado == .atual ? Tema.ouroClaro : Tema.textoSecundario)
        }
    }

    private var rotuloDeAcessibilidade: String {
        switch estado {
        case .feita: return "Série \(numero), feita"
        case .atual: return "Série \(numero), em curso"
        case .futura: return "Série \(numero), a fazer"
        }
    }
}

/// O botão pequeno "−"/"+" ao lado das bolinhas.
private struct BotaoDeNumero: View {
    let rotulo: String
    let rotuloDeAcessibilidade: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text(rotulo)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Tema.ouroClaro)
                .frame(width: 32, height: 32)
                .background(Color.white.opacity(0.06), in: Capsule())
                .overlay(Capsule().stroke(Tema.ouro.opacity(0.2), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(rotuloDeAcessibilidade)
    }
}