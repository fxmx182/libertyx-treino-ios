import SwiftUI
import TreinoCore

/// Aba "Histórico": os dias (o mais novo primeiro) com o que foi feito em cada um.
struct HistoricoView: View {
    let historico: HistoricoStore

    var body: some View {
        NavigationStack {
            Group {
                if historico.historico.registros.isEmpty {
                    Vazio()
                } else {
                    ListaDeDias(dias: diasDoHistorico(),
                                totalDeExercicios: historico.historico.registros.count)
                }
            }
            .fundoDeTela()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Os dias do Core (`porDia`) embrulhados em `DiaFeito`.
    private func diasDoHistorico() -> [DiaFeito] {
        return historico.historico.porDia().map { DiaFeito(dia: $0.dia, registros: $0.registros) }
    }
}

/// Nada feito ainda: um símbolo e o convite.
private struct Vazio: View {
    var body: some View {
        ContentUnavailableView {
            Label("Seu primeiro treino aparece aqui", systemImage: "figure.strengthtraining.traditional")
        } description: {
            Text("Faça um exercício na aba Treinar e ele aparece nesta lista.")
        }
    }
}

/// Um dia do histórico, com `id` próprio (a tupla do Core não serve de `id`).
private struct DiaFeito: Identifiable {
    let dia: Date
    let registros: [RegistroDeExercicio]
    var id: Date { dia }
}

/// Um cartão por dia, do mais novo para o mais antigo.
private struct ListaDeDias: View {
    let dias: [DiaFeito]
    let totalDeExercicios: Int

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Cabecalho(totalDeExercicios: totalDeExercicios)
                ForEach(dias) { item in
                    DiaDeHistorico(dia: item.dia, registros: item.registros)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.visible)
    }
}

private struct Cabecalho: View {
    let totalDeExercicios: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Histórico")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Tema.texto)
            Text(Formatacao.contagem(totalDeExercicios, singular: "registro", plural: "registros"))
                .font(.subheadline)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// O dia (nome), o resumo do dia e uma linha por exercício.
private struct DiaDeHistorico: View {
    let dia: Date
    let registros: [RegistroDeExercicio]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(Formatacao.diaDoHistorico(dia))
                    .font(.headline)
                    .foregroundStyle(Tema.texto)
                Spacer()
                Text(resumoDoDia)
                    .font(.caption)
                    .foregroundStyle(Tema.textoSecundario)
            }
            ForEach(registros) { registro in
                LinhaDeRegistro(registro: registro)
            }
        }
    }

    private var resumoDoDia: String {
        let series = registros.reduce(0) { $0 + $1.series.count }
        let volume = registros.reduce(0.0) { $0 + Formatacao.volume($1.series) }
        var partes = [Formatacao.contagem(series, singular: "série", plural: "séries")]
        if volume > 0 { partes.append(Formatacao.quilos(volume)) }
        return partes.joined(separator: " · ")
    }
}

/// "Supino reto" — "4 séries · 40 reps · 1.200 kg" — 14:32.
private struct LinhaDeRegistro: View {
    let registro: RegistroDeExercicio

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(registro.nomeDoExercicio)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(Tema.texto)
                Spacer()
                Text(Formatacao.hora(registro.data))
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Tema.textoSecundario)
            }
            Text(resumo)
                .font(.caption)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .cartao()
    }

    private var resumo: String {
        var partes = [Formatacao.contagem(registro.series.count, singular: "série", plural: "séries")]
        let repeticoes = registro.series.reduce(0) { $0 + ($1.repeticoes ?? 0) }
        if repeticoes > 0 { partes.append("\(repeticoes) reps") }
        let volume = Formatacao.volume(registro.series)
        if volume > 0 { partes.append(Formatacao.quilos(volume)) }
        return partes.joined(separator: " · ")
    }
}