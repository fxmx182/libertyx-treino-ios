import SwiftUI

/// O cartão "Hoje" em ouro: o que foi feito no dia, e a chama dos dias seguidos.
struct CartaoDeHoje: View {
    let historico: HistoricoStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Hoje")
                    .font(.headline)
                Spacer()
                Chama(dias: historico.diasSeguidos())
            }
            if historico.feitosHoje().isEmpty {
                Text("Nenhum treino hoje. Escolha um grupo abaixo.")
                    .font(.subheadline)
                    .opacity(0.8)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 20) {
                    Coluna(valor: "\(historico.feitosHoje().count)", rotulo: "exercícios")
                    Coluna(valor: "\(historico.seriesDeHoje())", rotulo: "séries")
                    Coluna(valor: Formatacao.tempo(historico.tempoDeHoje()), rotulo: "tempo")
                }
            }
        }
        .padding(18)
        .cartaoDeOuro()
    }
}

/// Número grande (monoespaçado) com o rótulo embaixo.
private struct Coluna: View {
    let valor: String
    let rotulo: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(valor)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text(rotulo)
                .font(.caption)
                .opacity(0.75)
        }
    }
}

/// A chama: "🔥 3 dias seguidos".
private struct Chama: View {
    let dias: Int

    var body: some View {
        Text(texto)
            .font(.footnote.weight(.semibold))
            .padding(.vertical, 5)
            .padding(.horizontal, 10)
            .background(Color.black.opacity(0.12), in: Capsule())
    }

    private var texto: String {
        if dias == 0 { return "🔥 treine hoje para começar" }
        return "🔥 \(Formatacao.contagem(dias, singular: "dia", plural: "dias")) seguidos"
    }
}