import SwiftUI
import TreinoCore

/// A tela cheia do "Exercício realizado": explosão de ouro no fundo, a medalha
/// que entra na mola, o confete discreto, os números em 2 × 2 e os botões de saída.
struct TelaRealizado: View {
    let exercicio: Exercicio
    let resumo: ResumoDoExercicio
    /// Dá para voltar com mais uma série (`.realizado` e o total abaixo de 20).
    let podeMaisUmaSerie: Bool
    let concluir: () -> Void
    let maisUmaSerie: () -> Void

    /// A medalha entra crescendo (a mola do app) quando a tela aparece.
    @State private var entrada = false

    var body: some View {
        ZStack {
            Tema.fundo.ignoresSafeArea()
            ExplosaoDourada()
            Confete()
            VStack(spacing: 0) {
                // O bloco medalha+título+grade centralizado na altura; os botões
                // embaixo ("Mais uma série" como texto, abaixo do "Concluir").
                Spacer(minLength: 0)
                VStack(spacing: 24) {
                    Medalha(entrando: entrada)
                    Cabecalho(nome: exercicio.nome)
                    GradeDeNumeros(resumo: resumo, ehTempo: exercicio.tipo == .tempo)
                }
                Spacer(minLength: 24)
                VStack(spacing: 12) {
                    Button("Concluir", action: concluir)
                        .buttonStyle(BotaoOuro())
                        .accessibilityLabel("Concluir e voltar para a lista")
                    if podeMaisUmaSerie {
                        Button("Mais uma série", action: maisUmaSerie)
                            .buttonStyle(BotaoDeTexto())
                    }
                }
            }
            .padding(.horizontal, Tema.margem)
            .padding(.vertical, 30)
        }
        .onAppear {
            withAnimation(Tema.mola) { entrada = true }
        }
    }

    private struct Cabecalho: View {
        let nome: String

        var body: some View {
            VStack(spacing: 6) {
                Text("Exercício realizado")
                    .font(.system(size: 28, weight: .bold))
                    .tracking(-0.5)
                    .foregroundStyle(Tema.texto)
                    .multilineTextAlignment(.center)
                Text(nome)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

/// A medalha: ouro em degradê, o `checkmark` escuro grande e o anel fino em volta.
private struct Medalha: View {
    let entrando: Bool

    var body: some View {
        ZStack {
            Circle().fill(Tema.degradeOuro)
            Image(systemName: "checkmark")
                .font(.system(size: 56, weight: .bold))
                .foregroundStyle(Tema.sobreOuro)
        }
        .frame(width: 120, height: 120)
        .overlay(Circle().stroke(Tema.ouroClaro.opacity(0.55), lineWidth: Tema.tracoBorda)
            .padding(6))
        .shadow(color: Tema.ouro.opacity(0.35), radius: 24, y: 10)
        .scaleEffect(entrando ? 1 : 0.8)
        .opacity(entrando ? 1 : 0)
        .accessibilityLabel("Exercício concluído")
    }
}

/// Os números em cartões 2 × 2: séries, repetições, tempo e volume.
private struct GradeDeNumeros: View {
    let resumo: ResumoDoExercicio
    let ehTempo: Bool

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)], spacing: 12) {
            CartaoDeNumero(valor: "\(resumo.series)", rotulo: "Séries")
            CartaoDeNumero(valor: repeticoes, rotulo: ehTempo ? "Segundos" : "Repetições")
            CartaoDeNumero(valor: tempo, rotulo: "Tempo")
            CartaoDeNumero(valor: volume, rotulo: "Volume")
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

    private var volume: String {
        return resumo.volume > 0 ? Formatacao.quilos(resumo.volume) : "—"
    }
}

private struct CartaoDeNumero: View {
    let valor: String
    let rotulo: String

    var body: some View {
        VStack(spacing: 4) {
            Text(valor)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Tema.texto)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            Text(rotulo.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.4)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .cartaoLX()
    }
}