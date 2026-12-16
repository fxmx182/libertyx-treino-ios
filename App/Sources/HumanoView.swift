import SceneKit
import SwiftUI
import TreinoCore

/// O avatar do exercício com o humano exportado na 007h: o `.dae` do corpo e
/// o JSON de animacao do Core. Se faltar um dos dois, mostra um aviso em vez
/// de travar (o texto do exercicio continua normalmente).
struct HumanoView: View {
    let exercicio: Exercicio
    let corpo: String            // "mulher" ou "homem" (a escolha de Ajustes)
    let tocando: Bool
    let velocidade: Double
    let lado: Bool               // false = frente, true = lado

    var body: some View {
        if let humano = SCNScene(named: "Avatar.scnassets/humano-\(corpo).dae"),
           let animacao = carregarAnimacao() {
            HumanoCena(exercicio: exercicio, humano: humano, animacao: animacao,
                       tocando: tocando, velocidade: velocidade, lado: lado)
        } else {
            Aviso(texto: "Avatar indisponivel para \(exercicio.nome) no corpo \(corpo): falta o modelo ou a animacao.")
        }
    }

    /// JSON da animacao em `Animacoes/` no bundle (pasta do `project.yml`).
    /// O nome segue o da 007h: `anim-<id>-<corpo>.json`.
    private func carregarAnimacao() -> AnimacaoEsqueletal? {
        let nome = "anim-\(exercicio.id)-\(corpo)"
        guard let url = Bundle.main.url(forResource: nome, withExtension: "json",
                                        subdirectory: "Animacoes"),
              let dados = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(AnimacaoEsqueletal.self, from: dados)
    }
}

/// Aviso quando falta o modelo ou a animacao.
private struct Aviso: View {
    let texto: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(texto)
                .font(.subheadline)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(uiColor: .secondarySystemBackground)))
    }
}