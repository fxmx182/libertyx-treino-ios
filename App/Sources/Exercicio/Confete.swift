import SwiftUI

/// Confete simples do "Exercício realizado": partículas de ouro e bege que saem
/// do centro e caem em ~1,5 s. Desenhado com `Canvas` — nenhuma imagem.
struct Confete: View {
    private static let duracao: TimeInterval = 1.5
    private static let totalDeParticulas = 34

    /// Quando o confete nasceu (o `Canvas` conta a partir daqui).
    private let inicio = Date()

    var body: some View {
        TimelineView(.animation) { linhaDoTempo in
            Canvas { contexto, tamanho in
                let decorrido = linhaDoTempo.date.timeIntervalSince(inicio)
                guard decorrido < Self.duracao else { return }
                let progresso = decorrido / Self.duracao
                for indice in 0..<Self.totalDeParticulas {
                    desenhar(indice: indice, progresso: progresso, contexto: contexto, tamanho: tamanho)
                }
            }
        }
        .allowsHitTesting(false)
    }

    /// Uma partícula: sai do centro num ângulo fixo e cai com o quadrado do tempo.
    private func desenhar(indice: Int, progresso: Double, contexto: GraphicsContext, tamanho: CGSize) {
        let angulo = Double(indice) * 2.39996  // ângulo de ouro: nunca empilha
        let alcance = 0.18 + 0.34 * variacao(indice, modulo: 13, divisor: 13)
        let centro = CGPoint(x: tamanho.width / 2, y: tamanho.height * 0.38)

        let x = centro.x + cos(angulo) * alcance * tamanho.width * progresso
        let queda = progresso * progresso * tamanho.height * 0.55
        let y = centro.y + sin(angulo) * alcance * tamanho.width * (0.4 + 0.6 * progresso) + queda

        let lado = 4 + 5 * variacao(indice, modulo: 7, divisor: 7)
        let retangulo = CGRect(x: x - lado / 2, y: y, width: lado, height: lado * 1.4)

        var tinta = contexto
        tinta.opacity = max(0, 1 - progresso * 1.1)
        let cor = indice.isMultiple(of: 2) ? Tema.ouro : Tema.textoSecundario
        tinta.fill(Path(ellipseIn: retangulo), withStyle: .color(cor))
    }

    /// Pseudo-aleatório determinável (0...1) a partir do índice: sem `random()`.
    private func variacao(_ indice: Int, modulo: Int, divisor: Double) -> Double {
        return Double((indice * 37) % modulo) / divisor
    }
}