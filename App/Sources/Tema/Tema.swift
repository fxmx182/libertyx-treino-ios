import SwiftUI

/// A identidade visual da LibertyX Treino: preto-marrom quente, ouro só no que
/// importa, muito respiro. Um lugar só para cores, forma e movimento — nenhuma
/// tela escolhe cor ou canto solto.
enum Tema {
    // MARK: - Cores

    /// Fundo da tela: preto quente.
    static let fundo = cor(0x0B0907)
    /// Cartão comum (um degrau acima do fundo).
    static let cartao = cor(0x16120D)
    /// Cartão elevado (o que fica por cima: balão do Personal, campo flutuante).
    static let cartaoElevado = cor(0x1F1913)
    /// Linha fina de 1 pt entre cartão e fundo.
    static let linhaFina = Color.white.opacity(0.06)

    static let texto = cor(0xF5EFE6)
    static let textoSecundario = cor(0x9C8F7D)
    static let textoTerciario = cor(0x5E5548)

    // MARK: - Ouro

    static let ouroClaro = cor(0xFFE08A)
    static let ouro = cor(0xF5B700)
    static let ouroEscuro = cor(0xC98A0B)

    /// O degradê do ícone: ponta clara, meio ouro, base escura. Só em botão
    /// principal, anel de progresso, medalha e conquistas.
    static let degradeOuro = LinearGradient(
        colors: [ouroClaro, ouro, ouroEscuro],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    /// Texto sobre ouro: marrom quase preto.
    static let sobreOuro = cor(0x1A1208)

    /// Cor de acento do sistema (`.tint`) é o ouro.
    static let acento = ouro

    // MARK: - Forma

    /// Canto do cartão (`.continuous` em tudo).
    static let canto: CGFloat = 24
    /// Canto miúdo: pílula de ícone, campo de texto.
    static let cantoPequeno: CGFloat = 14
    /// Grade de 8 pt: o espaçamento e o padding são múltiplos dela.
    static let grade: CGFloat = 8
    /// Margem lateral de todas as telas.
    static let margem: CGFloat = 20
    /// Borda de todo cartão: 0,5 pt da linha fina (sem sombra pesada).
    static let tracoBorda: CGFloat = 0.5

    // MARK: - Movimento

    /// A mola do app: cartões, pílulas e telas que entram.
    static let mola = Animation.spring(response: 0.35, dampingFraction: 0.8)
    /// Cardápio encolhe a 0,97 ao apertar.
    static let escalaAoApertar: CGFloat = 0.97
}

/// sRGB a partir de um hex tipo `0x0B0907` (RRGGBB).
func cor(_ hex: Int) -> Color {
    Color(red: Double((hex >> 16) & 0xFF) / 255,
          green: Double((hex >> 8) & 0xFF) / 255,
          blue: Double(hex & 0xFF) / 255)
}

extension View {
    /// O preto quente da tela, cobrindo a área inteira.
    func fundoDeTela() -> some View {
        background(Tema.fundo.ignoresSafeArea())
    }

    /// Números do treino (timer, séries, kg): arredondado e monoespaçado.
    func numero() -> some View {
        fontDesign(.rounded).monospacedDigit()
    }
}

// Nota: `numero()` vale também para `Text` (Text é View); não precisa de uma
// segunda versão na extensão de `Text`.