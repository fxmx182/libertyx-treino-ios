import SwiftUI
import UIKit
import TreinoCore

/// Um balão do chat: a pessoa à direita (ouro, texto escuro), o Personal à
/// esquerda (cartão escuro, avatar em ouro).
///
/// O texto do Personal é Markdown simples (listas com "-" e **negrito**); o da
/// pessoa é texto puro. Os dois são selecionáveis e têm "Copiar" no menu.
struct BalaoDoChat: View {
    let mensagem: MensagemDoChat

    /// O Canto do balão: o mesmo dos cartões, um pouco menor.
    private static let canto: CGFloat = 18

    /// O texto em Markdown (só o Personal); Markdown que não dá para ler fica cru.
    private var atribuido: AttributedString {
        guard mensagem.papel == .personal else { return AttributedString(mensagem.texto) }
        let opcoes = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: mensagem.texto, options: opcoes))
            ?? AttributedString(mensagem.texto)
    }

    var body: some View {
        switch mensagem.papel {
        case .usuario:
            HStack {
                Spacer(minLength: 40)
                conteudo(ouro: true)
            }
        case .personal:
            HStack(alignment: .top, spacing: 8) {
                AvatarDoPersonal()
                conteudo(ouro: false)
                Spacer(minLength: 40)
            }
        }
    }

    /// O balão em si: ouro (a pessoa) ou cartão escuro (o Personal).
    private func conteudo(ouro: Bool) -> some View {
        Group {
            if ouro {
                Text(mensagem.texto)
                    .font(.subheadline)
                    .foregroundStyle(Tema.sobreOuro)
                    .textSelection(.enabled)
            } else {
                Text(atribuido)
                    .font(.subheadline)
                    .foregroundStyle(Tema.texto)
                    .textSelection(.enabled)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(fundo(ouro: ouro), in: RoundedRectangle(cornerRadius: Self.canto, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Self.canto, style: .continuous)
            .stroke(ouro ? Tema.ouroClaro.opacity(0.35) : Tema.linhaFina, lineWidth: Tema.tracoBorda))
        .frame(maxWidth: 0.82, alignment: ouro ? .trailing : .leading)
        .contextMenu {
            Button {
                UIPasteboard.general.string = mensagem.texto
            } label: {
                Label("Copiar", systemImage: "doc.on.doc")
            }
        }
    }

    /// O fundo do balão como estilo (o `.background(_:in:)` só aceita ShapeStyle,
    /// e degradê e cor são tipos diferentes: `AnyShapeStyle` junta os dois).
    private func fundo(ouro: Bool) -> AnyShapeStyle {
        if ouro { return AnyShapeStyle(Tema.degradeOuro) }
        return AnyShapeStyle(Tema.cartao)
    }
}

/// O avatar do Personal: círculo de ouro com o halter.
private struct AvatarDoPersonal: View {
    var body: some View {
        Image(systemName: "dumbbell.fill")
            .font(.caption2.weight(.bold))
            .foregroundStyle(Tema.sobreOuro)
            .frame(width: 28, height: 28)
            .background(Circle().fill(Tema.degradeOuro))
            .overlay(Circle().stroke(Tema.ouroClaro.opacity(0.4), lineWidth: Tema.tracoBorda))
            .shadow(color: Tema.ouro.opacity(0.25), radius: 8, y: 4)
            .accessibilityHidden(true)
    }
}