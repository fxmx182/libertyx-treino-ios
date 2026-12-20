import SwiftUI
import TreinoCore

/// O teclado próprio do app para o peso e as repetições: o valor grande no
/// visor, atalhos (−5, −2,5, +2,5, +5) e um teclado de 12 teclas com vírgula.
///
/// Substitui o teclado do sistema, que não tinha "Enter" para fechar e, num
/// iPhone com região de fora do Brasil, digitava ponto em vez de vírgula. A
/// regra de digitação (o valor selecionado, as casas, o máximo) está no Core,
/// em `EntradaNumerica`.
struct TecladoDeValor: View {
    @Environment(\.dismiss) private var fechar
    @Binding var texto: String
    let titulo: String
    let sufixo: String?
    let atalhos: [Double]
    @State private var entrada: EntradaNumerica

    init(texto: Binding<String>, titulo: String, sufixo: String?,
         casasDecimais: Int, atalhos: [Double]) {
        _texto = texto
        self.titulo = titulo
        self.sufixo = sufixo
        self.atalhos = atalhos
        _entrada = State(initialValue: EntradaNumerica(texto: texto.wrappedValue,
                                                       casasDecimais: casasDecimais,
                                                       maximo: 999))
    }

    var body: some View {
        VStack(spacing: 16) {
            topo
            visor
            fileiraDeAtalhos
            teclas
            Button(action: confirmar) {
                Label("Pronto", systemImage: "checkmark")
            }
            .buttonStyle(BotaoOuro(altura: 56))
        }
        .padding(.horizontal, Tema.margem)
        .padding(.top, 22)
        .padding(.bottom, 10)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Tema.fundo)
        .sensoryFeedback(.selection, trigger: entrada.texto)
        .presentationDetents([.height(620)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Tema.fundo)
        .presentationCornerRadius(Tema.canto)
    }

    private var topo: some View {
        HStack {
            Button("Cancelar") { fechar() }
                .buttonStyle(BotaoDeTexto())
            Spacer()
            Versalete(texto: titulo)
            Spacer()
            Button("Limpar") { entrada.limpar() }
                .buttonStyle(BotaoDeTexto())
        }
    }

    /// O número grande. Em ouro enquanto está "selecionado" (a primeira tecla troca).
    private var visor: some View {
        VStack(spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(entrada.texto.isEmpty ? "0" : entrada.texto)
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(entrada.texto.isEmpty ? Tema.textoTerciario
                                     : (entrada.substituir ? Tema.ouro : Tema.texto))
                    .contentTransition(.numericText())
                    .animation(.snappy(duration: 0.15), value: entrada.texto)
                if let sufixo {
                    Text(sufixo)
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundStyle(Tema.textoSecundario)
                }
            }
            Text(dica)
                .font(.footnote)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .cartaoLX()
        .accessibilityElement(children: .combine)
    }

    private var dica: String {
        if entrada.texto.isEmpty { return sufixo == "kg" ? "Sem peso (só o corpo)" : "Em branco" }
        return entrada.substituir ? "Digite para trocar" : " "
    }

    private var fileiraDeAtalhos: some View {
        HStack(spacing: 8) {
            ForEach(atalhos, id: \.self) { delta in
                Button { entrada.somar(delta) } label: {
                    Text(rotulo(delta))
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(delta > 0 ? Tema.ouro : Tema.texto)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(Tema.cartaoElevado, in: Capsule())
                        .overlay(Capsule().stroke(delta > 0 ? Tema.ouro.opacity(0.35) : Tema.linhaFina,
                                                  lineWidth: Tema.tracoBorda))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(delta > 0 ? "Mais" : "Menos") \(EntradaNumerica.formatar(abs(delta), casas: 2))")
            }
        }
    }

    private var teclas: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3),
                  spacing: 10) {
            ForEach(1...9, id: \.self) { numero in
                Tecla(rotulo: "\(numero)") { entrada.digitar(numero) }
            }
            if entrada.casasDecimais > 0 {
                Tecla(rotulo: ",") { entrada.virgula() }
                    .accessibilityLabel("Vírgula")
            } else {
                Color.clear.frame(height: 58)
            }
            Tecla(rotulo: "0") { entrada.digitar(0) }
            Tecla(simbolo: "delete.left") { entrada.apagar() }
                .accessibilityLabel("Apagar")
        }
    }

    private func rotulo(_ delta: Double) -> String {
        (delta > 0 ? "+" : "−") + EntradaNumerica.formatar(abs(delta), casas: 2)
    }

    private func confirmar() {
        texto = entrada.valor.map { EntradaNumerica.formatar($0, casas: entrada.casasDecimais) } ?? ""
        fechar()
    }
}

/// Uma tecla do teclado: 58 pt de altura, cartão elevado, número arredondado.
private struct Tecla: View {
    var rotulo: String = ""
    var simbolo: String?
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Group {
                if let simbolo {
                    Image(systemName: simbolo).font(.system(size: 22, weight: .medium))
                } else {
                    Text(rotulo).font(.system(size: 28, weight: .medium, design: .rounded))
                }
            }
            .foregroundStyle(Tema.texto)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .contentShape(Rectangle())
        }
        .buttonStyle(EstiloDaTecla())
    }
}

private struct EstiloDaTecla: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Tema.cartao : Tema.cartaoElevado,
                        in: RoundedRectangle(cornerRadius: Tema.cantoPequeno, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Tema.cantoPequeno, style: .continuous)
                .stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.snappy(duration: 0.12), value: configuration.isPressed)
    }
}
