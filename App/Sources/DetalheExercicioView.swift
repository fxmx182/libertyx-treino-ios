import SwiftUI
import TreinoCore

/// Detalhe do exercício: avatar 3D no topo (~45% da tela), controles e as
/// seções de texto.
struct DetalheExercicioView: View {
    let exercicio: Exercicio
    @AppStorage("corpo") private var corpo = "mulher"
    @State private var tocando = true
    @State private var velocidade = 1.0
    @State private var lado = false

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    // `.id(corpo)` recria a vista SceneKit quando o corpo muda
                    // em Ajustes (o SCNView existente não troca de modelo).
                    HumanoView(exercicio: exercicio, corpo: corpo, tocando: tocando,
                               velocidade: velocidade, lado: lado)
                        .id(corpo)
                        .frame(height: geo.size.height * 0.45)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    Controles(tocando: $tocando, velocidade: $velocidade, lado: $lado)
                    Secao(texto: "Músculos") { SecaoMusculos(exercicio: exercicio) }
                    Secao(texto: "Execução") {
                        ForEach(Array(exercicio.execucao.enumerated()), id: \.offset) { indice, passo in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(indice + 1).").foregroundStyle(.secondary)
                                Text(passo)
                            }
                        }
                    }
                    Secao(texto: "Dicas") { ListaDePontos(itens: exercicio.dicas, simbolo: "checkmark") }
                    Secao(texto: "Erros comuns") { ListaDePontos(itens: exercicio.errosComuns, simbolo: "xmark") }
                    Secao(texto: "Respiração") { Text(exercicio.respiracao) }
                }
                .padding()
            }
        }
        .navigationTitle(exercicio.nome)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Tocar/pausar, velocidade 0,5× / 1× e frente/lado da câmera.
private struct Controles: View {
    @Binding var tocando: Bool
    @Binding var velocidade: Double
    @Binding var lado: Bool

    var body: some View {
        HStack(spacing: 12) {
            Button {
                tocando.toggle()
            } label: {
                Label(tocando ? "Pausar" : "Tocar", systemImage: tocando ? "pause.fill" : "play.fill")
            }
            .buttonStyle(.borderedProminent)

            Picker("Velocidade", selection: $velocidade) {
                Text("0,5×").tag(0.5)
                Text("1×").tag(1.0)
            }
            .pickerStyle(.segmented)
            .frame(width: 130)

            Button {
                lado.toggle()
            } label: {
                Label(lado ? "Lado" : "Frente", systemImage: "camera.rotate")
            }
            .buttonStyle(.bordered)
        }
    }
}

/// Título de seção + conteúdo.
private struct Secao<Conteudo: View>: View {
    let texto: String
    @ViewBuilder var conteudo: Conteudo

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(texto).font(.headline)
            conteudo
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Primários em tom forte, secundários em tom mais fraco (mesmas cores do avatar).
private struct SecaoMusculos: View {
    let exercicio: Exercicio

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            LinhaMusculos(musculos: exercicio.musculosPrimarios,
                          cor: Color(uiColor: AvatarCena.corPrimaria), peso: .semibold)
            if !exercicio.musculosSecundarios.isEmpty {
                LinhaMusculos(musculos: exercicio.musculosSecundarios,
                              cor: Color(uiColor: AvatarCena.corSecundaria), peso: .regular)
            }
        }
    }
}

private struct LinhaMusculos: View {
    let musculos: [GrupoMuscular]
    let cor: Color
    let peso: Font.Weight

    var body: some View {
        HStack(spacing: 8) {
            Circle().fill(cor).frame(width: 10, height: 10)
            Text(musculos.isEmpty ? "nenhum" : musculos.map(\.nome).joined(separator: ", "))
                .fontWeight(peso)
        }
        .font(.subheadline)
    }
}

private struct ListaDePontos: View {
    let itens: [String]
    let simbolo: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(itens, id: \.self) { item in
                Label(item, systemImage: simbolo)
                    .font(.subheadline)
            }
        }
    }
}