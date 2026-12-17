import SwiftUI

/// O convite que aparece na primeira vez que a aba Personal abre: um cartão
/// curto e o formulário logo abaixo. "Agora não" fecha sem nada preenchido.
struct ConviteDoPerfil: View {
    @Environment(\.dismiss) private var fechar
    let perfil: PerfilStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ConviteDoTexto()
                    FormularioDoPerfil(perfil: perfil)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 28)
            }
            .fundoDeTela()
            .navigationTitle("Conte um pouco sobre você")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Agora não") { fechar() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Feito") { fechar() }
                }
            }
        }
    }
}

/// O porquê: o Personal responde melhor quem sabe o objetivo, o nível e o que
/// incomoda no corpo. Nada sai do aparelho além da mensagem do chat.
private struct ConviteDoTexto: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "bubble.left.and.text.bubble.right.fill")
                    .font(.title3)
                    .foregroundStyle(Tema.degradeOuro)
                Text("Quanto ele sabe de você, melhor a resposta.")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Tema.texto)
            }
            Text("Peso, altura, objetivo e o que incomoda no corpo. Dá para pular qualquer campo e deixar tudo em branco.")
                .font(.caption)
                .foregroundStyle(Tema.textoSecundario)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .cartao()
    }
}