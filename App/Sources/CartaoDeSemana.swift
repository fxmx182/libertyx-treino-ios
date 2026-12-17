import SwiftUI
import TreinoCore

/// O cartão "Sua semana" do Início: sete barras (uma por dia), a sequência de
/// dias seguidos e três números embaixo.
///
/// Barrinha de verdade, não `Chart`: o dia treinado é ouro (largura 14, cantos 7,
/// altura proporcional às séries); o dia de folga é a barrinha de 6 pt na cor da
/// linha fina. Hoje é o rótulo em ouro; os rótulos têm três letras ("SEG", "TER"…).
struct CartaoDeSemana: View {
    let historico: HistoricoStore

    /// Um dia da semana, do mais antigo para o de hoje.
    private struct DiaDaSemana: Identifiable {
        let dia: Date
        let series: Int
        let volume: Double
        let ehHoje: Bool
        /// A letra de baixo ("S", "T", "Q"...).
        let letra: String
        var id: Date { dia }
        var treinou: Bool { series > 0 }
    }

    private var dias: [DiaDaSemana] {
        let agora = Date()
        let calendario = Calendar.current
        let primeiro = calendario.date(byAdding: .day, value: -6, to: calendario.startOfDay(for: agora)) ?? agora
        let registros = historico.historico.registros.filter { $0.data >= primeiro }
        return (0..<7).map { passo in
            let dia = calendario.date(byAdding: .day, value: passo, to: primeiro) ?? agora
            let doDia = registros.filter { calendario.isDate($0.data, inSameDayAs: dia) }
            return DiaDaSemana(dia: dia,
                               series: doDia.reduce(0) { $0 + $1.series.count },
                               volume: Formatacao.volume(doDia.flatMap(\.series)),
                               ehHoje: calendario.isDateInToday(dia),
                               letra: Formatacao.letraDoDia(dia))
        }
    }

    private var seriesDaSemana: Int { dias.reduce(0) { $0 + $1.series } }
    private var volumeDaSemana: Double { dias.reduce(0) { $0 + $1.volume } }
    private var tempoDaSemana: TimeInterval {
        historico.historico.registros
            .filter { $0.data >= dias.first?.dia ?? Date() }
            .reduce(0) { $0 + $1.duracao }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Versalete(texto: "Sua semana")
                Spacer(minLength: 8)
                SequenciaDeDias(total: historico.diasSeguidos())
            }
            grafico
            HStack(spacing: 6) {
                ForEach(dias) { dia in
                    Text(dia.letra)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(dia.ehHoje ? Tema.ouro : Tema.textoTerciario)
                        .frame(maxWidth: .infinity)
                }
            }
            ColunasDaSemana(series: seriesDaSemana, volume: volumeDaSemana,
                            tempo: tempoDaSemana)
        }
        .padding(Tema.grade * 2)
        .cartaoLX()
    }

    private var grafico: some View {
        let maior = max(1, dias.map(\.series).max() ?? 1)
        return HStack(alignment: .bottom, spacing: 6) {
            ForEach(dias) { dia in
                BarraDoDia(series: dia.series, maior: maior)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 76)
    }
}

/// A barrinha de um dia: ouro proporcional às séries (largura 14, cantos 7) ou,
/// na folga, a barrinha de 6 pt na cor da linha fina.
private struct BarraDoDia: View {
    let series: Int
    let maior: Int

    private var treinou: Bool { series > 0 }

    private var altura: CGFloat {
        let fracao = CGFloat(series) / CGFloat(maior)
        return 20 + fracao * 56
    }

    var body: some View {
        Group {
            if treinou {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(Tema.degradeOuro)
                    .frame(width: 14, height: altura)
            } else {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(Tema.linhaFina)
                    .frame(width: 14, height: 6)
            }
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
        .accessibilityHidden(true)
    }
}

/// A sequência de dias seguidos: 🔥 e o número grande.
private struct SequenciaDeDias: View {
    let total: Int

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "flame.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Tema.ouro)
            Text("\(total)")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Tema.texto)
            Text(total == 1 ? "dia seguido" : "dias seguidos")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Tema.textoSecundario)
        }
        .accessibilityLabel("\(total) dias seguidos de treino")
    }
}

/// Os três números embaixo do gráfico, separados por linhas finas.
private struct ColunasDaSemana: View {
    let series: Int
    let volume: Double
    let tempo: TimeInterval

    var body: some View {
        HStack(spacing: 0) {
            Coluna(rotulo: "Séries", valor: "\(series)")
            Divisoria()
            Coluna(rotulo: "Volume", valor: Formatacao.quilos(volume))
            Divisoria()
            Coluna(rotulo: "Tempo", valor: Formatacao.tempo(tempo))
        }
        .padding(.top, 2)
    }

    private struct Divisoria: View {
        var body: some View {
            Rectangle().fill(Tema.linhaFina).frame(width: Tema.tracoBorda, height: 28)
        }
    }

    private struct Coluna: View {
        let rotulo: String
        let valor: String

        var body: some View {
            VStack(alignment: .center, spacing: 4) {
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
            .frame(maxWidth: .infinity)
        }
    }
}