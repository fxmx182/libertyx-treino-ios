import SwiftUI
import TreinoCore

/// Um cartão da grade inicial: todos com 120 pt e o mesmo esquadro —
/// quadradinho do grupo no alto à esquerda, seta discreta no alto à direita,
/// nome e contagem presos embaixo (mesma linha de base em todos os cartões).
struct CartaoDeGrupo: View {
    let grupo: GrupoDoApp
    let total: Int

    private var cor: Color { GrupoVisual.corDoGrupo(grupo) }
    private var simbolo: String { GrupoVisual.simbolo(grupo) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                QuadradoDeIcone(simbolo: simbolo, cor: cor, lado: 40, fonte: 18)
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Tema.textoTerciario)
                    .accessibilityHidden(true)
            }
            Spacer(minLength: 0)
            Text(grupo.nome)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Tema.texto)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(Formatacao.contagem(total, singular: "exercício", plural: "exercícios"))
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Tema.textoSecundario)
                .lineLimit(1)
                .padding(.top, 2)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: 120)
        .cartaoLX()
    }
}
