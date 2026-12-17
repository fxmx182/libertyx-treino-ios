import SwiftUI
import TreinoCore

/// A tela cheia do "Exercício realizado": selo com confete, resumo em três
/// cartões e os botões de saída ("Concluir" e "Fazer mais uma série").
struct TelaRealizado: View {
    let exercicio: Exercicio
    let resumo: ResumoDoExercicio
    /// Dá para voltar com mais uma série (`.realizado` e o total abaixo de 20).
    let podeMaisUmaSerie: Bool
    let concluir: () -> Void
    let maisUmaSerie: () -> Void

    @State private var puloDoSelo = false

    var body: some View {
        ZStack {
            Tema.degradeFundo.ignoresSafeArea()
            Confete()
            VStack(spacing: 16) {
                Selo(pulando: puloDoSelo)
                Text("Exercício realizado!")
                    .font(.title.bold())
                    .foregroundStyle(Tema.texto)
                    .multilineTextAlignment(.center)
                Text(exercicio.nome)
                    .font(.subheadline)
                    .foregroundStyle(Tema.textoSecundario)
                    .multilineTextAlignment(.center)
                CartoesDoResumo(resumo: resumo, ehTempo: exercicio.tipo == .tempo)
                volumeDoResumo
                Spacer(minLength: 0)
                Button("Concluir", action: concluir)
                    .buttonStyle(BotaoOuro())
                    .accessibilityLabel("Concluir e voltar para a lista")
                if podeMaisUmaSerie {
                    Button("Fazer mais uma série", action: maisUmaSerie)
                        .buttonStyle(BotaoDeContorno())
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 30)
        }
        .onAppear { puloDoSelo = true }
    }

    /// O volume só aparece quando houve peso com repetição em alguma série.
    @ViewBuilder
    private var volumeDoResumo: some View {
        if resumo.volume > 0 {
            Text("Volume \(Formatacao.quilos(resumo.volume))")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Tema.ouroClaro)
        }
    }
}

/// O círculo de ouro com o `checkmark`: dá um pulso quando a tela aparece.
private struct Selo: View {
    let pulando: Bool

    var body: some View {
        ZStack {
            Circle().fill(Tema.degradeOuro)
            Circle().stroke(Tema.ouroClaro.opacity(0.6), lineWidth: 2)
            Image(systemName: "checkmark")
                .font(.system(size: 56, weight: .bold))
                .foregroundStyle(Tema.sobreOuro)
                .symbolEffect(.bounce, value: pulando)
        }
        .frame(width: 116, height: 116)
        .shadow(color: Tema.ouro.opacity(0.35), radius: 22, y: 8)
        .accessibilityLabel("Exercício concluído")
    }
}

/// Três cartões: séries, repetições (ou segundos) e tempo total.
private struct CartoesDoResumo: View {
    let resumo: ResumoDoExercicio
    let ehTempo: Bool

    var body: some View {
        HStack(spacing: 10) {
            CartaoDeResumo(valor: "\(resumo.series)", rotulo: "séries")
            CartaoDeResumo(valor: repeticoes, rotulo: ehTempo ? "segundos" : "repetições")
            CartaoDeResumo(valor: tempo, rotulo: "tempo")
        }
    }

    /// Sem repetição registrada, o cartão mostra um travessão.
    private var repeticoes: String {
        return resumo.repeticoes > 0 ? "\(resumo.repeticoes)" : "—"
    }

    private var tempo: String {
        guard let duracao = resumo.duracao else { return "—" }
        return Formatacao.tempoDoExercicio(duracao)
    }
}

private struct CartaoDeResumo: View {
    let valor: String
    let rotulo: String

    var body: some View {
        VStack(spacing: 3) {
            Text(valor)
                .font(.title3.weight(.bold))
                .foregroundStyle(Tema.ouroClaro)
                .monospacedDigit()
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(rotulo)
                .font(.caption)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .cartao()
    }
}