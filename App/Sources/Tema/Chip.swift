import SwiftUI

/// O chip rolável de filtro (equipamento na lista do grupo): vidro com texto
/// secundário; o selecionado é ouro com texto escuro.
struct Chip: View {
    let titulo: String
    let selecionado: Bool
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text(titulo)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(selecionado ? Tema.sobreOuro : Tema.textoSecundario)
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(fundo)
        }
        .buttonStyle(.plain)
        .animation(Tema.mola, value: selecionado)
    }

    /// Cápsula de vidro sempre; por cima, o ouro quando selecionado.
    @ViewBuilder
    private var fundo: some View {
        ZStack {
            Capsule().fill(Tema.cartao)
            Capsule().stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda)
            if selecionado { Capsule().fill(Tema.degradeOuro) }
        }
    }
}

/// O chip de número da série (a pílula 1…N da tela do exercício): 30 pt, ouro
/// cheio na feita (número escuro), contorno de ouro pulsando na atual, contorno
/// fraco na futura.
struct PildoraDeSerie: View {
    let numero: Int
    let estado: EstadoDaSerie
    let pulsando: Bool

    var body: some View {
        ZStack {
            disco
            Circle().stroke(borda, lineWidth: Tema.tracoBorda)
            conteudo
        }
        .frame(width: 30, height: 30)
        .scaleEffect(pulsando ? 1.1 : 1)
        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulsando)
        .accessibilityLabel(rotuloDeAcessibilidade)
    }

    /// O círculo de trás: o `fill` leva um estilo, não uma `View` — por isso cada
    /// caso desenha o círculo inteiro.
    @ViewBuilder
    private var disco: some View {
        switch estado {
        case .feita: Circle().fill(Tema.degradeOuro)
        case .atual: Circle().fill(Tema.ouro.opacity(0.14))
        case .futura: Circle().fill(Color.white.opacity(0.04))
        }
    }

    private var borda: Color {
        switch estado {
        case .feita: Tema.ouroClaro.opacity(0.5)
        case .atual: Tema.ouro
        case .futura: Tema.linhaFina
        }
    }

    @ViewBuilder
    private var conteudo: some View {
        if estado == .feita {
            Image(systemName: "checkmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Tema.sobreOuro)
        } else {
            Text("\(numero)")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(estado == .atual ? Tema.ouro : Tema.textoTerciario)
        }
    }

    private var rotuloDeAcessibilidade: String {
        switch estado {
        case .feita: return "Série \(numero), feita"
        case .atual: return "Série \(numero), em curso"
        case .futura: return "Série \(numero), a fazer"
        }
    }
}

/// Feita, atual ou futura (a série da pílula numerada).
enum EstadoDaSerie: Equatable {
    case feita, atual, futura
}