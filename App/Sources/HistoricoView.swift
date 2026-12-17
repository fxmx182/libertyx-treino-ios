import SwiftUI
import TreinoCore

/// Aba "Histórico": o resumo do mês em um cartão e, abaixo, a linha do tempo —
/// um ponto de ouro por dia, uma linha fina ligando os pontos e um cartão por
/// exercício.
struct HistoricoView: View {
    let historico: HistoricoStore

    var body: some View {
        Group {
            if historico.historico.registros.isEmpty {
                Vazio()
            } else {
                Conteudo(dias: diasDoHistorico(),
                         registros: historico.historico.registros)
            }
        }
        .fundoDeTela()
        .toolbar(.hidden, for: .navigationBar)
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
            Label("Seu primeiro treino aparece aqui",
                  systemImage: "figure.strengthtraining.traditional")
        } description: {
            Text("Faça um exercício na aba Treinar e ele aparece nesta linha do tempo.")
        }
    }
}

/// Um dia do histórico, com `id` próprio (a tupla do Core não serve de `id`).
private struct DiaFeito: Identifiable {
    let dia: Date
    let registros: [RegistroDeExercicio]
    var id: Date { dia }
}

/// A lista: resumo do mês em cima e a linha do tempo dos dias.
private struct Conteudo: View {
    let dias: [DiaFeito]
    let registros: [RegistroDeExercicio]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tema.grade * 3) {
                ResumoDoMes(dias: dias.count, registros: registros)
                LinhaDoTempo(dias: dias)
            }
            .padding(.horizontal, Tema.margem)
            .padding(.top, 16)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
        .background(alignment: .top) { Brilho(opacidade: 0.08) }
    }
}

/// O topo do histórico: o mês em versalete e o título, SEM cartão (o fundo
/// atrás do cabeçalho saía cortado); só os três números ficam num cartão próprio.
private struct ResumoDoMes: View {
    let dias: Int
    let registros: [RegistroDeExercicio]

    private var series: Int { registros.reduce(0) { $0 + $1.series.count } }
    private var volume: Double { registros.reduce(0) { $0 + Formatacao.volume($1.series) } }

    private var nomeDoMes: String {
        Date().formatted(.dateTime.month(.wide).year().locale(Formatacao.local))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Versalete(texto: nomeDoMes)
            TituloGrande(texto: "Histórico")
            HStack(spacing: 6) {
                ColunaDoMes(rotulo: "Treinos", valor: "\(dias)")
                ColunaDoMes(rotulo: "Séries", valor: "\(series)")
                ColunaDoMes(rotulo: "Volume", valor: Formatacao.quilos(volume))
            }
            .padding(.top, 2)
            .padding(Tema.grade * 2)
            .cartaoLX()
        }
    }

    private struct ColunaDoMes: View {
        let rotulo: String
        let valor: String

        var body: some View {
            VStack(alignment: .leading, spacing: 4) {
                Text(rotulo.uppercased())
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(Tema.textoSecundario)
                Text(valor)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Tema.texto)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Um ponto de ouro por dia e a linha fina que liga os pontos.
private struct LinhaDoTempo: View {
    let dias: [DiaFeito]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(Array(dias.enumerated()), id: \.element.id) { indice, dia in
                DiaDeHistorico(dia: dia.dia, registros: dia.registros,
                               primeiro: indice == 0, ultimo: indice == dias.count - 1)
            }
        }
    }
}

/// O dia em versalete, o resumo do dia e um cartão por exercício.
private struct DiaDeHistorico: View {
    let dia: Date
    let registros: [RegistroDeExercicio]
    let primeiro: Bool
    let ultimo: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            TrilhoDeDia(primeiro: primeiro, ultimo: ultimo)
            VStack(alignment: .leading, spacing: 10) {
                Versalete(texto: Formatacao.diaDoHistorico(dia))
                Text(resumoDoDia)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Tema.textoTerciario)
                ForEach(registros) { registro in
                    LinhaDeRegistro(registro: registro)
                }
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

/// O ponto e os trechos de linha acima e abaixo dele (a linha é flexível, então
/// ela cresce até o fim do dia).
private struct TrilhoDeDia: View {
    let primeiro: Bool
    let ultimo: Bool

    var body: some View {
        VStack(spacing: 0) {
            if !primeiro { Linha(altura: 10) }
            Circle()
                .fill(Tema.ouro)
                .frame(width: 8, height: 8)
                .shadow(color: Tema.ouro.opacity(0.45), radius: 6)
            if !ultimo { Linha(altura: nil) }
        }
        .frame(width: 8)
    }

    /// A linha fina de 0,5 pt; sem altura, ela estica até o fim do dia.
    private struct Linha: View {
        let altura: CGFloat?

        var body: some View {
            Rectangle()
                .fill(Tema.linhaFina)
                .frame(width: Tema.tracoBorda, height: altura)
                .padding(.vertical, 4)
        }
    }
}

/// "Supino reto" — hora à direita, "4 séries · 40 reps · 1.200 kg" embaixo.
private struct LinhaDeRegistro: View {
    let registro: RegistroDeExercicio

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(registro.nomeDoExercicio)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Tema.texto)
                    .lineLimit(2)
                Spacer(minLength: 8)
                Text(Formatacao.hora(registro.data))
                    .font(.system(size: 12, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(Tema.textoSecundario)
            }
            Text(resumo)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .cartaoLX()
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