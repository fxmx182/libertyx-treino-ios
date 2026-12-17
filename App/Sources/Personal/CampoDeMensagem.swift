import SwiftUI

/// O campo de escrever do chat: várias linhas e, à direita, enviar ou parar.
///
/// Enquanto o Personal responde o botão de enviar vira "Parar" (cancela a Task).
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
                .font(.subheadline)
                .foregroundStyle(Tema.texto)
                .tint(Tema.acento)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.06),
                            in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Tema.borda, lineWidth: 1))

            if enviando {
                Button(action: parar) {
                    Label("Parar", systemImage: "stop.fill")
                        .labelStyle(.titleAndIcon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Tema.ouroClaro)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .background(Color.white.opacity(0.08), in: Capsule())
                        .overlay(Capsule().stroke(Tema.ouro.opacity(0.35), lineWidth: 1))
                }
                .buttonStyle(.plain)
            } else {
                Button(action: enviar) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 34))
                        // Ouro (degradê) quando dá para mandar; cinza quando não.
                        .foregroundStyle(pronto
                            ? AnyShapeStyle(Tema.degradeOuro)
                            : AnyShapeStyle(Tema.textoSecundario.opacity(0.5)))
                }
                .buttonStyle(.plain)
                .disabled(!pronto)
            }
        }
    }
}