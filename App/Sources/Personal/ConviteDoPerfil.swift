import SwiftUI

/// O convite que aparece na primeira vez que a aba Personal abre: um cartão
/// curto e o formulário logo abaixo. "Agora não" fecha sem nada preenchido.
struct ConviteDoPerfil: View {
    @Environment(\.dismiss) private var fechar
    let perfil: PerfilStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Tema.grade * 2) {
                    ConviteDoTexto()
                    FormularioDoPerfil(perfil: perfil, aoSalvar: { fechar() })
                }
                .padding(.horizontal, Tema.margem)
                .padding(.top, Tema.grade * 2)
                .padding(.bottom, 28)
            }
            .fundoDeTela()
            .background(alignment: .top) { Brilho(opacidade: 0.08) }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .tecladoComOK()
            .navigationTitle("Conte um pouco sobre você")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Agora não") { fechar() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Feito") {
                        perfil.salvar()
                        fechar()
                    }
                }
            }
        }
    }
}

/// O porquê: o Personal responde melhor quem sabe o objetivo, o nível e o que
/// incomoda no corpo. Nada sai do aparelho além da mensagem do chat.
private struct ConviteDoTexto: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade * 2) {
            HStack(spacing: 12) {
                QuadradoDeIcone(simbolo: "bubble.left.and.text.bubble.right.fill",
                                cor: Tema.ouro, lado: 40, fonte: 18)
                Text("Quanto ele sabe de você, melhor a resposta.")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Tema.texto)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("Peso, altura, objetivo e o que incomoda no corpo. Dá para pular qualquer campo e deixar tudo em branco.")
                .font(.system(size: 13))
                .foregroundStyle(Tema.textoSecundario)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tema.grade * 2)
        .cartaoLX()
    }
}