import SwiftUI

/// Títulos grandes: 34 pt bold com tracking apertado (o título de cada tela).
struct TituloGrande: View {
    let texto: String

    var body: some View {
        Text(texto)
            .font(.system(size: 34, weight: .bold))
            .tracking(-0.6)
            .foregroundStyle(Tema.texto)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Rótulo em versalete: 11 pt semibold, MAIÚSCULAS, letras espaçadas, cor
/// secundária. É como o app nomeia as coisas ("HOJE", "SÉRIE", "GRUPOS").
///
/// O texto já vem em maiúsculas de quem chama; `uppercased()` aqui garante.
struct Versalete: View {
    let texto: String
    /// Ouro quando o rótulo marca algo que importa (a conquista do dia).
    var ouro = false

    var body: some View {
        Text(texto.uppercased())
            .font(.system(size: 11, weight: .semibold))
            .tracking(1.4)
            .foregroundStyle(ouro ? Tema.ouro : Tema.textoSecundario)
    }
}

/// O número grande do app: rounded semibold, dígitos monoespaçados e transição
/// numérica quando o valor muda (o timer do descanso, a série atual).
struct NumeroGrande: View {
    let texto: String
    var tamanho: CGFloat = 72
    var cor: Color = Tema.texto

    var body: some View {
        Text(texto)
            .font(.system(size: tamanho, weight: .semibold, design: .rounded))
            .tracking(-1)
            .monospacedDigit()
            .contentTransition(.numericText())
            .foregroundStyle(cor)
            .minimumScaleFactor(0.6)
            .lineLimit(1)
    }
}