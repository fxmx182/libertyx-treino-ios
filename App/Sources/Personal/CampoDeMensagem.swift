import SwiftUI

/// O campo de escrever do chat: uma cápsula de vidro que flutua sobre o chat e,
/// à direita, o círculo de ouro que envia (ou para a resposta).
///
/// Enquanto o Personal responde, o botão de enviar vira "Parar" (cancela a Task).
struct CampoDeMensagem: View {
    @Binding var texto: String
    let enviando: Bool
    let enviar: () -> Void
    let parar: () -> Void

    /// O texto que vale para mandar (sem espaço das pontas).
    private var pronto: Bool {
        return !texto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("Pergunte ao seu Personal…", text: $texto, axis: .vertical)
                .lineLimit(1...5)
                .font(.system(size: 15))
                .foregroundStyle(Tema.texto)
                .tint(Tema.ouro)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.ultraThinMaterial,
                            in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
                .shadow(color: Color.black.opacity(0.35), radius: 18, y: 8)

            BotaoDeEnvio(pronto: pronto, enviando: enviando, enviar: enviar, parar: parar)
        }
    }
}

/// O círculo à direita: ouro com a seta quando dá para mandar, vidro quando a
/// resposta está chegando ("Parar") e apagado quando não há nada para enviar.
private struct BotaoDeEnvio: View {
    let pronto: Bool
    let enviando: Bool
    let enviar: () -> Void
    let parar: () -> Void

    var body: some View {
        Button(action: acao) {
            Image(systemName: enviando ? "stop.fill" : "arrow.up")
                .font(.system(size: enviando ? 13 : 17, weight: .bold))
                .foregroundStyle(cor)
                .frame(width: 44, height: 44)
                .background(fundo, in: Circle())
                .overlay(Circle().stroke(borda, lineWidth: Tema.tracoBorda))
        }
        .buttonStyle(.plain)
        .disabled(!enviando && !pronto)
        .accessibilityLabel(enviando ? "Parar a resposta" : "Enviar")
    }

    private var acao: () -> Void { enviando ? parar : enviar }

    private var cor: AnyShapeStyle {
        if enviando { return AnyShapeStyle(Tema.ouroClaro) }
        return AnyShapeStyle(pronto ? Tema.sobreOuro : Tema.textoTerciario)
    }

    private var fundo: AnyShapeStyle {
        if enviando { return AnyShapeStyle(Color.white.opacity(0.08)) }
        if pronto { return AnyShapeStyle(Tema.degradeOuro) }
        return AnyShapeStyle(Color.white.opacity(0.05))
    }

    private var borda: Color {
        if enviando { return Tema.ouro.opacity(0.35) }
        return pronto ? Tema.ouroClaro.opacity(0.4) : Tema.linhaFina
    }
}