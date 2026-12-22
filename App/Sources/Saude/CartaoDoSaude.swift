import SwiftUI
import TreinoCore

/// Nos Ajustes: mandar cada ida à academia ao app Saúde (e, dele, ao Fitness).
struct CartaoDoSaude: View {
    let saude: SaudeStore
    let temPeso: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.grade) {
            Versalete(texto: "Apple Saúde e Fitness", ouro: true)
            Alternativa(ligado: saude.envio.ligado,
                        rotulo: "Enviar treinos para o Saúde",
                        descricao: "Cada ida à academia vira um treino no Fitness",
                        simbolo: "heart.fill") { saude.ajustar($0) }
            Text(explicacao)
                .font(.caption)
                .foregroundStyle(Tema.textoTerciario)
                .fixedSize(horizontal: false, vertical: true)
            if let erro = saude.erro {
                Label(erro, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundStyle(Tema.ouroClaro)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Tema.grade * 2)
        .cartaoLX()
    }

    private var explicacao: String {
        let calorias = temPeso
            ? "Vão a data, a duração e as calorias, estimadas pelo peso do seu perfil."
            : "Vão a data e a duração. Para ir também a estimativa de calorias, ponha seu peso no perfil."
        return calorias + " Se você já grava a musculação no Apple Watch, deixe desligado para não repetir."
    }
}
