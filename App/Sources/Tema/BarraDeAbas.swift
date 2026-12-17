import SwiftUI

/// Uma das quatro abas do app.
struct AbaDeNavegacao: Identifiable {
    let id: Int
    let nome: String
    let simbolo: String
}

/// A barra de abas própria, flutuante: cápsula de `.ultraThinMaterial` sobre o
/// escuro, ícones, e na aba ativa uma pílula dourada atrás (`matchedGeometryEffect`)
/// com o nome ao lado do ícone.
///
/// O app não usa o `TabView` do sistema: cada aba tem seu `NavigationStack` e a
/// barra é um `ZStack` por cima (assim some na tela do exercício, que vem por
/// cima de tudo, e na conversa, que esconde pela `rota`).
struct BarraDeAbas: View {
    let abas: [AbaDeNavegacao]
    @Binding var selecionada: Int

    @Namespace private var namespace

    var body: some View {
        HStack(spacing: 4) {
            ForEach(abas) { aba in
                botao(aba)
            }
        }
        .padding(6)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
        .shadow(color: Color.black.opacity(0.4), radius: 20, y: 8)
        .animation(Tema.mola, value: selecionada)
        .sensoryFeedback(.selection, trigger: selecionada)
    }

    private func botao(_ aba: AbaDeNavegacao) -> some View {
        let ativa = aba.id == selecionada
        return Button {
            selecionada = aba.id
        } label: {
            HStack(spacing: 6) {
                Image(systemName: aba.simbolo)
                    .font(.system(size: 16, weight: .semibold))
                if ativa {
                    Text(aba.nome)
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(1)
                        .fixedSize()
                }
            }
            .foregroundStyle(ativa ? Tema.sobreOuro : Tema.textoSecundario)
            .padding(.horizontal, ativa ? 16 : 0)
            .frame(maxWidth: ativa ? nil : .infinity, minHeight: 44)
            .background {
                if ativa {
                    Capsule()
                        .fill(Tema.degradeOuro)
                        .matchedGeometryEffect(id: "pildora", in: namespace)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(aba.nome)
    }
}