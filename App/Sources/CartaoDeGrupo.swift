import SwiftUI
import TreinoCore

/// Um cartão da grade inicial: 120 pt de altura (todos os cartões), o
/// quadradinho do grupo (40 pt), o nome e a contagem, e o símbolo enorme de
/// fundo saindo pela metade pelo canto de baixo à direita (opacidade 0,05,
/// nunca atrás do nome). O `Spacer` fixo mantém o nome na mesma linha de base.
struct CartaoDeGrupo: View {
    let grupo: GrupoDoApp
    let total: Int

    private var cor: Color { GrupoVisual.corDoGrupo(grupo) }
    private var simbolo: String { GrupoVisual.simbolo(grupo) }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            SimboloDeMarca(simbolo: simbolo)
                .offset(x: 30, y: 44)
            VStack(alignment: .leading, spacing: 0) {
                QuadradoDeIcone(simbolo: simbolo, cor: cor, lado: 40, fonte: 18)
                Spacer(minLength: Tema.grade)
                Text(grupo.nome)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Tema.texto)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(Formatacao.contagem(total, singular: "exercício", plural: "exercícios"))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
                    .padding(.top, 2)
            }
            .padding(.top, 12)
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(height: 120)
        .clipShape(RoundedRectangle(cornerRadius: Tema.canto, style: .continuous))
        .cartaoLX()
    }
}