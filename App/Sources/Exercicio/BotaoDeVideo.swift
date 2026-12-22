import SwiftUI
import TreinoCore

/// "Ver vídeo" em cápsula: abre o YouTube no vídeo de como se faz.
struct BotaoDeVideo: View {
    let exercicio: Exercicio

    var body: some View {
        Link(destination: exercicio.linkDoVideo) {
            Label("Ver vídeo", systemImage: "play.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Tema.ouro)
                .padding(.vertical, 7)
                .padding(.horizontal, 12)
                .background(Tema.cartao, in: Capsule())
                .overlay(Capsule().stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
                .fixedSize()
        }
        .accessibilityHint("Abre o YouTube")
    }
}

/// O cartão do guia "Como fazer": o vídeo escolhido e a busca de outros.
struct CartaoDeVideo: View {
    let exercicio: Exercicio

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade * 2) {
            Versalete(texto: "Vídeo")
            HStack(spacing: 12) {
                BotaoDeVideo(exercicio: exercicio)
                Spacer(minLength: 0)
                Link("Outros vídeos", destination: exercicio.linkDeMaisVideos)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Tema.textoSecundario)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tema.grade * 2)
        .cartaoLX()
    }
}
