import SwiftUI

/// A identidade visual da LibertyX Treino: preto-marrom quente com ouro (a mesma
/// paleta do ícone). Um lugar só para cores e degradês — nenhuma tela escolhe
/// cor solta.
enum Tema {
    // MARK: - Fundo

    /// Fundo da tela: quase preto quente em degradê vertical sutil.
    static let degradeFundo = LinearGradient(
        colors: [cor(0x14100B), cor(0x1E1710)],
        startPoint: .top, endPoint: .bottom)

    // MARK: - Superfície (cartões)

    static let superficie = cor(0x231B12)
    /// Borda de 1 pt de ouro a 15 % (junto com `canto`).
    static let borda = ouro.opacity(0.15)
    static let canto: CGFloat = 20
    static let sombra = Color.black.opacity(0.4)

    // MARK: - Ouro

    static let ouroClaro = cor(0xFFE08A)
    static let ouro = cor(0xF5B700)
    static let ouroEscuro = cor(0xC98A0B)

    /// O degradê do ícone: ponta clara, meio ouro, base escura.
    static let degradeOuro = LinearGradient(
        colors: [ouroClaro, ouro, ouroEscuro],
        startPoint: .topLeading, endPoint: .bottomTrailing)

    /// Texto sobre ouro: marrom quase preto.
    static let sobreOuro = cor(0x1A1208)

    // MARK: - Texto

    static let texto = Color.white.opacity(0.95)
    static let textoSecundario = cor(0xBFAF95)

    /// Cor de acento do sistema (`.tint`) é o ouro.
    static let acento = ouro
}

/// sRGB a partir de um hex tipo `0x14100B` (RRGGBB).
func cor(_ hex: Int) -> Color {
    Color(red: Double((hex >> 16) & 0xFF) / 255,
          green: Double((hex >> 8) & 0xFF) / 255,
          blue: Double(hex & 0xFF) / 255)
}

extension View {
    /// Fundo da tela LibertyX: o degradê quente cobrindo a tela inteira.
    func fundoDeTela() -> some View {
        background(Tema.degradeFundo.ignoresSafeArea())
    }

    /// Números do treino (timer, séries, kg): arredondado e monoespaçado.
    func numero() -> some View {
        fontDesign(.rounded).monospacedDigit()
    }
}

// Nota: `numero()` vale também para `Text` (Text é View); não precisa de uma
// segunda versão na extensão de `Text`.