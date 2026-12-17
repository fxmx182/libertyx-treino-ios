import SwiftUI

/// O registro da série sem teclado: dois cartões lado a lado ("REPS" e "PESO"),
/// cada um com "−", o valor e "+". O passo do peso é 2,5 kg e segurar o botão
/// acelera; tocar no número abre o teclado, se a pessoa quiser escrever.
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
            CartaoDeValor(rotulo: ehTempo ? "Segundos" : "Reps", texto: $repeticoes,
                          passo: 1, decimal: false, sufixo: nil)
            CartaoDeValor(rotulo: "Peso", texto: $peso, passo: 2.5, decimal: true,
                          sufixo: "kg")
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

    var body: some View {
        VStack(spacing: 10) {
            Versalete(texto: rotulo)
            HStack(spacing: 8) {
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
        .frame(maxWidth: .infinity)
        .cartaoLX()
    }

    /// O valor (e o "kg" atrás): tocar aqui abre o teclado.
    private var campo: some View {
        HStack(spacing: 3) {
            TextField(rotulo, text: $texto)
                .keyboardType(decimal ? .decimalPad : .numberPad)
                .textFieldStyle(.plain)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Tema.texto)
                .multilineTextAlignment(.center)
            if let sufixo {
                Text(sufixo)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Soma o passo ao valor atual (nunca abaixo de zero) e reescreve o campo.
    private func mudar(_ delta: Double) {
        let atual = decimal
            ? (Formatacao.decimalDoCampo(texto) ?? 0)
            : Double(Formatacao.inteiroDoCampo(texto) ?? 0)
        let novo = max(0, atual + delta)
        texto = decimal ? Formatacao.pesoParaCampo(novo) : String(Int(novo))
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