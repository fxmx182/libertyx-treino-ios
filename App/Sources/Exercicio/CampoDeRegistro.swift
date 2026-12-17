import SwiftUI

/// A linha discreta de registro: repetições e peso da série em curso.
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
            CampoNumerico(texto: $repeticoes,
                          rotulo: ehTempo ? "Segundos" : "Reps",
                          sufixo: nil,
                          decimal: false)
            CampoNumerico(texto: $peso,
                          rotulo: "Peso",
                          sufixo: "kg",
                          decimal: true)
        }
        .font(.footnote)
        .foregroundStyle(Tema.textoSecundario)
    }
}

/// Rótulo em cima do campo; o valor em ouro claro, com um sufixo à direita.
private struct CampoNumerico: View {
    @Binding var texto: String
    let rotulo: String
    let sufixo: String?
    let decimal: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(rotulo)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Tema.textoSecundario)
            HStack(spacing: 4) {
                TextField(rotulo, text: $texto)
                    .keyboardType(decimal ? .decimalPad : .numberPad)
                    .textFieldStyle(.plain)
                    .foregroundStyle(Tema.ouroClaro)
                    .monospacedDigit()
                if let sufixo {
                    Text(sufixo).foregroundStyle(Tema.textoSecundario.opacity(0.8))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.06),
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Tema.borda, lineWidth: 1))
        }
        .frame(maxWidth: .infinity)
    }
}