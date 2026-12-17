import SwiftUI

/// O balão de sistema quando a resposta não veio (sem internet, 429, 503, 401):
/// a mensagem do servidor (ou uma em pt-BR) e o botão "Tentar de novo".
struct BalaoDeErro: View {
    let mensagem: String
    let tentarDeNovo: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade * 2) {
            HStack(alignment: .top, spacing: 12) {
                QuadradoDeIcone(simbolo: "exclamationmark.triangle.fill", cor: Tema.ouro,
                                lado: 36, fonte: 15)
                Text(mensagem)
                    .font(.system(size: 14))
                    .foregroundStyle(Tema.texto)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button("Tentar de novo", action: tentarDeNovo)
                .buttonStyle(BotaoDeContorno())
        }
        .padding(16)
        .cartaoLX()
    }
}