import SwiftUI
import TreinoCore

/// Um cartão da grade inicial: 124 pt de altura, o quadradinho do grupo (40 pt),
/// o nome em 17 semibold, a contagem e o símbolo do grupo enorme saindo pelo canto
/// de baixo à direita (opacidade 0,06).
struct CartaoDeGrupo: View {
    let grupo: GrupoDoApp
    let total: Int

    private var cor: Color { GrupoVisual.corDoGrupo(grupo) }
    private var simbolo: String { GrupoVisual.simbolo(grupo) }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            SimboloDeMarca(simbolo: simbolo)
                .padding(6)
            VStack(alignment: .leading, spacing: 0) {
                QuadradoDeIcone(simbolo: simbolo, cor: cor, lado: 40, fonte: 18)
                Spacer(minLength: Tema.grade)
                Text(grupo.nome)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Tema.texto)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(Formatacao.contagem(total, singular: "exercício", plural: "exercícios"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .padding(.top, 2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(height: 124)
        .clipShape(RoundedRectangle(cornerRadius: Tema.canto, style: .continuous))
        .cartaoLX()
    }
}