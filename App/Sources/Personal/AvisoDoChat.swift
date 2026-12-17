import SwiftUI

/// A conversa vazia: o aviso discreto no fim de tudo e as sugestões em chips.
struct AvisoDoChat: View {
    let acao: (String) -> Void

    /// As quatro sugestões que aparecem quando a conversa está vazia.
    static let sugestoes = [
        "Monte um treino de 4 dias",
        "Quanto de proteína devo comer?",
        "Cardápio para emagrecer",
        "Como melhorar meu supino?",
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Orientações gerais; não substitui médico ou nutricionista.")
                .font(.caption)
                .foregroundStyle(Tema.textoSecundario)

            Text("Comece com uma destas:")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Tema.texto)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(Self.sugestoes, id: \.self) { sugestao in
                    Chip(titulo: sugestao, selecionado: false, acao: { acao(sugestao) })
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .cartao()
    }
}