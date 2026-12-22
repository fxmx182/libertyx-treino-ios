import SwiftUI
import TreinoCore

/// A linha de exercício (um cartão): nome, "3 × 8–12" e, à direita, o ✓ num
/// círculo de ouro quando já foi feito hoje — ou um chevron bem discreto.
///
/// É a mesma linha da busca do Início e da lista do grupo.
struct LinhaDeExercicio: View {
    let exercicio: Exercicio
    var feito = false
    /// Deixa lugar para o "…" que o `LinhaComMenu` põe por cima.
    var comMenu = false

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(exercicio.nome)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Tema.texto)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text("\(exercicio.seriesPadrao) × \(exercicio.repeticoes)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .numero()
            }
            Spacer(minLength: 8)
            if feito || !comMenu {
                Marcacao(feito: feito)
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, comMenu ? 48 : 16)
        .frame(minHeight: 68)
        .cartaoLX()
    }
}

/// O ✓ dourado do exercício feito ou o chevron discreto do que falta.
private struct Marcacao: View {
    let feito: Bool

    var body: some View {
        Group {
            if feito {
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Tema.sobreOuro)
                    .frame(width: 24, height: 24)
                    .background(Tema.ouro, in: Circle())
                    .accessibilityLabel("Feito hoje")
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Tema.textoTerciario)
            }
        }
    }
}

/// Até duas etiquetas de equipamento e o "+N" quando tem mais.
/// `internal` (sem `private`): o `DetalheExercicioView` usa este chip de outro arquivo.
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
                    .background(Tema.cartaoElevado, in: Capsule())
            }
            if equipamentos.count > 2 {
                Text("+\(equipamentos.count - 2)")
                    .font(.caption2)
                    .foregroundStyle(Tema.textoTerciario)
            }
        }
    }
}