import SwiftUI
import TreinoCore

/// O nome grande e a linha dos músculos, em texto secundário — sem chips: o
/// cabeçalho da tela do exercício é só o nome e o que ele trabalha.
struct CabecalhoDoExercicio: View {
    let exercicio: Exercicio

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(exercicio.nome)
                .font(.system(size: 26, weight: .semibold))
                .tracking(-0.4)
                .foregroundStyle(Tema.texto)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            HStack(spacing: 12) {
                Text(linhaDeMusculos)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .lineLimit(2)
                Spacer(minLength: 0)
                BotaoDeVideo(exercicio: exercicio)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Primários e secundários numa linha só, separados por "·".
    private var linhaDeMusculos: String {
        let todos = exercicio.musculosPrimarios + exercicio.musculosSecundarios
        return todos.prefix(4).map(\.nome).joined(separator: " · ")
    }
}