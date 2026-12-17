import SwiftUI
import TreinoCore

/// Um cartão da grade inicial: ícone colorido do grupo, nome e a contagem.
struct CartaoDeGrupo: View {
    let grupo: GrupoDoApp
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            IconeDoGrupo(grupo: grupo)
            Text(grupo.nome)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(Tema.texto)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(Formatacao.contagem(total, singular: "exercício", plural: "exercícios"))
                .font(.caption)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .cartao()
    }
}

/// Quadrado com a cor do grupo e o símbolo do grupo.
private struct IconeDoGrupo: View {
    let grupo: GrupoDoApp

    var body: some View {
        let cor = GrupoVisual.corDoGrupo(grupo)
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous).fill(cor.opacity(0.18))
            Image(systemName: GrupoVisual.simbolo(grupo))
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(cor)
        }
        .frame(width: 40, height: 40)
    }
}