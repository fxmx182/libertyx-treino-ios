import SwiftUI
import TreinoCore

/// O centro da tela: o anel de 280 pt (o `AnelLX`) com a série ou a contagem
/// regressiva do descanso dentro.
///
/// Em série: o avanço é o quanto já foi feito (1 de 4 = 25 %), o rótulo "SÉRIE",
/// o número da série em 72 pt e "de 4". No descanso: o avanço é o tempo que resta,
/// com o brilho de ouro por baixo do traço.
struct AnelDoExercicio: View {
    let fase: SessaoDeExercicio.Fase
    let serieAtual: Int
    let totalDeSeries: Int
    /// Quantas séries já foram concluídas (o avanço do anel em série).
    let seriesFeitas: Int
    /// Faixa do exercício: "8–12" (força) ou "30–45 s" (tempo).
    let faixa: String
    let ehTempo: Bool
    /// Segundos que faltam do descanso (0 fora dele).
    let restante: TimeInterval
    /// Quanto do descanso ainda resta (0...1); `nil` fora do descanso.
    let fracaoDoRestante: Double?
    /// Pulso quando o descanso acaba e a série volta.
    let pulsando: Bool

    private static let diametro: CGFloat = 280

    var body: some View {
        AnelLX(diametro: Self.diametro, traco: 12, fracao: fracao,
               brilho: fase == .descansando, pulsando: pulsando) {
            centro
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(rotulo)
    }

    /// O que o anel preenche: séries feitas, tempo que resta do descanso, ou tudo.
    private var fracao: Double? {
        switch fase {
        case .descansando: return fracaoDoRestante
        case .realizado: return 1
        case .emSerie:
            guard totalDeSeries > 0 else { return nil }
            return min(1, Double(seriesFeitas) / Double(totalDeSeries))
        }
    }

    @ViewBuilder
    private var centro: some View {
        VStack(spacing: 6) {
            if fase == .descansando {
                Versalete(texto: "Descanso")
                NumeroGrande(texto: Formatacao.descanso(restante), tamanho: 68, cor: Tema.ouroClaro)
            } else {
                Versalete(texto: "Série")
                NumeroGrande(texto: "\(serieAtual)")
                Text("de \(totalDeSeries)")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .numero()
                if fase == .emSerie {
                    Text(faixaDeRepeticoes)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Tema.textoTerciario)
                }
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