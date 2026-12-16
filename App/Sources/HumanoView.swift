import SceneKit
import SwiftUI
import TreinoCore

/// O avatar do exercicio com o humano exportado na 007h: o `.dae` do corpo e
/// o JSON de animacao do Core. Os dois carregam UMA vez, em `.task` — o `body`
/// roda a cada toque em Pausar/velocidade e recarregar o `.dae` de 8 MB e o
/// JSON de 3,7 MB toda vez travaria a tela. Se faltar um dos dois, mostra um
/// aviso em vez de travar (o texto do exercicio continua normalmente).
struct HumanoView: View {
    let exercicio: Exercicio
    let corpo: String            // "mulher" ou "homem" (a escolha de Ajustes)
    let tocando: Bool
    let velocidade: Double
    let lado: Bool               // false = frente, true = lado

    @State private var humano: SCNScene?
    @State private var animacao: AnimacaoEsqueletal?
    @State private var erro: String?

    var body: some View {
        conteudo
            .task { carregar() }
    }

    /// Carregando: ProgressView. Pronto: a cena. Falta modelo ou animacao: aviso.
    @ViewBuilder
    private var conteudo: some View {
        if let erro {
            Aviso(texto: erro)
        } else if let humano, let animacao {
            HumanoCena(exercicio: exercicio, humano: humano, animacao: animacao,
                       tocando: tocando, velocidade: velocidade, lado: lado)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// Carrega o modelo e a animacao. Quem usa esta vista poe `.id(corpo)`,
    /// entao a troca de corpo em Ajustes recria a vista e o `.task` roda de novo.
    private func carregar() {
        guard humano == nil, animacao == nil, erro == nil else { return }
        guard let cena = SCNScene(named: "Avatar.scnassets/humano-\(corpo).dae") else {
            erro = "Avatar indisponível para \(exercicio.nome) no corpo \(corpo): falta o modelo."
            return
        }
        guard let dados = carregarAnimacao() else {
            erro = "Avatar indisponível para \(exercicio.nome) no corpo \(corpo): falta a animação."
            return
        }
        humano = cena
        animacao = dados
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