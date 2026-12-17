import SwiftUI
import TreinoCore

/// A linha de exercício (cartão): nome, os equipamentos, "3 × 8–12" e o ✓
/// dourado quando já foi feito hoje. É a mesma linha da busca e da lista do grupo.
struct LinhaDeExercicio: View {
    let exercicio: Exercicio
    var feito = false

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(exercicio.nome)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(Tema.texto)
                    Spacer(minLength: 6)
                    if feito {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Tema.ouro)
                    }
                }
                ChipsDeEquipamento(equipamentos: exercicio.equipamentos)
                Text("\(exercicio.seriesPadrao) × \(exercicio.repeticoes)")
                    .font(.caption)
                    .foregroundStyle(Tema.textoSecundario)
                    .numero()
            }
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Tema.textoSecundario.opacity(0.7))
                .padding(.top, 3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .cartao()
    }
}

/// Até duas etiquetas de equipamento e o "+N" quando tem mais.
/// `internal`: o `DetalheExercicioView` usa este chip de outro arquivo.
struct ChipsDeEquipamento: View {
    let equipamentos: [Equipamento]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(equipamentos.prefix(2), id: \.self) { item in
                Text(item.nome)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .padding(.vertical, 3)
                    .padding(.horizontal, 7)
                    .background(Color.white.opacity(0.07), in: Capsule())
            }
            if equipamentos.count > 2 {
                Text("+\(equipamentos.count - 2)")
                    .font(.caption2)
                    .foregroundStyle(Tema.textoSecundario.opacity(0.8))
            }
        }
    }
}