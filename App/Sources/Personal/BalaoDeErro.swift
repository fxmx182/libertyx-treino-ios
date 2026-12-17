import SwiftUI

/// O balão de sistema quando a resposta não veio (sem internet, 429, 503, 401):
/// a mensagem do servidor (ou uma em pt-BR) e o botão "Tentar de novo".
struct BalaoDeErro: View {
    let mensagem: String
    let tentarDeNovo: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.subheadline)
                    .foregroundStyle(Tema.ouro)
                Text(mensagem)
                    .font(.subheadline)
                    .foregroundStyle(Tema.texto)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button("Tentar de novo", action: tentarDeNovo)
                .buttonStyle(BotaoDeContorno())
        }
        .padding(16)
        .cartao()
    }
}