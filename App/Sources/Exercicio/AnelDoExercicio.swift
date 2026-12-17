import SwiftUI
import TreinoCore

/// O centro da tela: o anel da série ou a contagem regressiva do descanso.
///
/// Em série: anel cheio em ouro fraco, "SÉRIE", "2/4" enorme e a faixa.
/// No descanso: o anel encolhe em ouro (traço 14 pt, ponta arredondada, `trim`
/// animado) e no meio ficam o tempo "1:00" e "DESCANSO". O tempo vem do relógio
/// (`fracaoDoRestante` é calculado a partir de `fimDoDescanso`).
struct AnelDoExercicio: View {
    let fase: SessaoDeExercicio.Fase
    let serieAtual: Int
    let totalDeSeries: Int
    /// Faixa do exercício: "8–12" (força) ou "30–45 s" (tempo).
    let faixa: String
    let ehTempo: Bool
    /// Segundos que faltam do descanso (0 fora dele).
    let restante: TimeInterval
    /// Quanto do descanso ainda resta (0...1); `nil` fora do descanso.
    let fracaoDoRestante: Double?
    /// Pulso quando o descanso acaba e a série volta.
    let pulsando: Bool

    private static let diametro: CGFloat = 260
    private static let traco: CGFloat = 14

    var body: some View {
        ZStack {
            Circle()
                .stroke(Tema.ouro.opacity(fase == .descansando ? 0.12 : 0.2),
                        lineWidth: Self.traco)
            if fase == .descansando, let fracaoDoRestante {
                arcoRestante(fracaoDoRestante)
            }
            centro
        }
        .frame(width: Self.diametro, height: Self.diametro)
        .scaleEffect(pulsando ? 1.05 : 1)
        .animation(.spring(response: 0.4, dampingFraction: 0.45), value: pulsando)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(rotulo)
    }

    /// A contagem que encolhe: ponta arredondada e movimento linear entre tiques.
    private func arcoRestante(_ fracao: Double) -> some View {
        Circle()
            .trim(from: 0, to: max(0, min(1, fracao)))
            .stroke(Tema.degradeOuro,
                    style: StrokeStyle(lineWidth: Self.traco, lineCap: .round))
            .rotationEffect(.degrees(-90))
            .animation(.linear(duration: 0.25), value: fracao)
    }

    @ViewBuilder
    private var centro: some View {
        if fase == .descansando {
            VStack(spacing: 4) {
                Text(Formatacao.descanso(restante))
                    .font(.system(size: 60, weight: .bold))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .foregroundStyle(Tema.ouroClaro)
                Rotulo(texto: "DESCANSO")
            }
        } else {
            VStack(spacing: 4) {
                Rotulo(texto: "SÉRIE")
                Text("\(serieAtual)/\(totalDeSeries)")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .foregroundStyle(Tema.texto)
                Text(faixaDeRepeticoes)
                    .font(.subheadline)
                    .foregroundStyle(Tema.textoSecundario)
                    .lineLimit(1)
            }
        }
    }

    /// "8–12 reps" na força; "30–45 s" já leva a unidade no tempo.
    private var faixaDeRepeticoes: String {
        ehTempo ? faixa : "\(faixa) reps"
    }

    /// Para o VoiceOver: "Descanso, faltam 42 segundos" / "Série 2 de 4, 8–12 reps".
    private var rotulo: Text {
        let segundos = Int(restante.rounded())
        if fase == .descansando {
            return Text("Descanso, faltam \(segundos) segundos")
        }
        return Text("Série \(serieAtual) de \(totalDeSeries), \(faixaDeRepeticoes)")
    }
}

/// Etiqueta pequena em caixa alta e letras espaçadas.
private struct Rotulo: View {
    let texto: String

    var body: some View {
        Text(texto)
            .font(.caption.weight(.semibold))
            .tracking(1.6)
            .foregroundStyle(Tema.textoSecundario)
    }
}