import SwiftUI
import TreinoCore

/// O topo da tela de execução: nome grande, os músculos e "3 × 8–12".
///
/// O "3" é o total em curso: o "−"/"+" da fileira muda e o texto acompanha.
struct CabecalhoDoExercicio: View {
    let exercicio: Exercicio
    let totalDeSeries: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(exercicio.nome)
                .font(.title2.weight(.bold))
                .foregroundStyle(Tema.texto)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            HStack(spacing: 8) {
                Text("\(totalDeSeries) × \(exercicio.repeticoes)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Tema.ouroClaro)
                    .numero()
                ChipsDeMusculosDoCabecalho(musculos: musculos)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Primários e secundários em uma linha só (os secundários mais apagados).
    private var musculos: [MusculoDeCabecalho] {
        exercicio.musculosPrimarios.prefix(3).map { MusculoDeCabecalho(musculo: $0, forte: true) }
            + exercicio.musculosSecundarios.prefix(2).map { MusculoDeCabecalho(musculo: $0, forte: false) }
    }
}

/// Um músculo do chip, com `id` próprio (o `ForEach` não aceita tupla).
private struct MusculoDeCabecalho: Identifiable {
    let musculo: GrupoMuscular
    let forte: Bool
    var id: String { musculo.rawValue }
}

private struct ChipsDeMusculosDoCabecalho: View {
    let musculos: [MusculoDeCabecalho]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(musculos) { item in
                Text(item.musculo.nome)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(item.forte ? Tema.textoSecundario : Tema.textoSecundario.opacity(0.7))
                    .lineLimit(1)
                    .padding(.vertical, 3)
                    .padding(.horizontal, 8)
                    .background(Color.white.opacity(item.forte ? 0.09 : 0.05), in: Capsule())
            }
        }
    }
}