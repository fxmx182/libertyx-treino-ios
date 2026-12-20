import SwiftUI
import TreinoCore

/// O registro da série sem teclado: dois cartões lado a lado ("REPS" e "PESO"),
/// cada um com "−", o valor e "+". O passo do peso é 2,5 kg e segurar o botão
/// acelera; tocar no número abre o `TecladoDeValor` (o teclado do próprio app).
///
/// Os campos já vêm com os valores sugeridos (a série anterior ou o último
/// registro do histórico) e podem ficar em branco — a série conta sem registro.
struct CampoDeRegistro: View {
    @Binding var repeticoes: String
    @Binding var peso: String
    /// Em exercício de tempo a "repetição" é contada em segundos.
    let ehTempo: Bool

    var body: some View {
        HStack(spacing: 12) {
            CartaoDeValor(texto: $repeticoes, rotulo: ehTempo ? "Segundos" : "Reps",
                          passo: ehTempo ? 5 : 1, decimal: false, sufixo: ehTempo ? "s" : nil,
                          atalhos: ehTempo ? [-15, -5, 5, 15] : [-2, -1, 1, 2])
            CartaoDeValor(texto: $peso, rotulo: "Peso", passo: 2.5, decimal: true,
                          sufixo: "kg", atalhos: [-5, -2.5, 2.5, 5])
        }
    }
}

/// Um dos cartões do registro: rótulo em versalete, "−", o valor e "+".
private struct CartaoDeValor: View {
    @Binding var texto: String
    let rotulo: String
    /// Quanto o "−"/"+" muda (1 repetição, 2,5 kg).
    let passo: Double
    /// O peso tem casa decimal; a repetição é inteira.
    let decimal: Bool
    var sufixo: String?
    /// Os atalhos do teclado (−5, −2,5, +2,5, +5 no peso).
    let atalhos: [Double]

    /// No modo captura `exercicio-peso` o teclado do peso já vem aberto.
    @State private var tecladoAberto = false

    var body: some View {
        VStack(spacing: 10) {
            Versalete(texto: rotulo)
            HStack(spacing: 4) {
                BotaoDePasso(simbolo: "minus",
                             rotuloDeAcessibilidade: "Um passo a menos em \(rotulo)",
                             acao: { mudar(-passo) })
                campo
                BotaoDePasso(simbolo: "plus",
                             rotuloDeAcessibilidade: "Um passo a mais em \(rotulo)",
                             acao: { mudar(passo) })
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
        .cartaoLX()
    }

    /// O valor (e o "kg" atrás) numa pílula: tocar abre o teclado do app.
    private var campo: some View {
        Button { tecladoAberto = true } label: {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(texto.isEmpty ? "—" : texto)
                    .font(.system(size: 22, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(texto.isEmpty ? Tema.textoTerciario : Tema.texto)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if let sufixo {
                    Text(sufixo)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Tema.textoSecundario)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Tema.cartaoElevado, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Tema.ouro.opacity(0.25), lineWidth: Tema.tracoBorda))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(rotulo): \(texto.isEmpty ? "em branco" : texto + (sufixo.map { " " + $0 } ?? ""))")
        .accessibilityHint("Toque para digitar")
        .sheet(isPresented: $tecladoAberto) {
            TecladoDeValor(texto: $texto, titulo: rotulo, sufixo: sufixo,
                           casasDecimais: decimal ? 2 : 0, atalhos: atalhos)
        }
        .onAppear {
            if decimal && ModoCaptura.tela() == .exercicioPeso { tecladoAberto = true }
        }
    }

    /// Soma o passo ao valor atual (nunca abaixo de zero) e reescreve o campo.
    private func mudar(_ delta: Double) {
        let atual = EntradaNumerica.ler(texto) ?? 0
        let novo = max(0, min(999, atual + delta))
        texto = EntradaNumerica.formatar(novo, casas: decimal ? 2 : 0)
    }
}

/// O botão redondo "−"/"+"; segurar repete o passo (0,12 s) e soltar para.
private struct BotaoDePasso: View {
    let simbolo: String
    let rotuloDeAcessibilidade: String
    let acao: () -> Void

    @State private var repetidor: Timer?

    var body: some View {
        Button(action: acao) {
            Image(systemName: simbolo)
                .font(.system(size: 13, weight: .bold))
        }
        .buttonStyle(BotaoDeIcone())
        .accessibilityLabel(rotuloDeAcessibilidade)
        .onLongPressGesture(minimumDuration: 0.35, maximumDistance: 30,
                            perform: {}, onPressingChanged: { segurar($0) })
        .onDisappear { parar() }
    }

    private func segurar(_ apertando: Bool) {
        parar()
        guard apertando else { return }
        repetidor = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { _ in acao() }
    }

    private func parar() {
        repetidor?.invalidate()
        repetidor = nil
    }
}