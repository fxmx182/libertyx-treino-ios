import SwiftUI
import TreinoCore

/// A linha do exercício com o "…" à direita: ver vídeo, pôr numa lista, ocultar
/// e, dentro de uma lista, subir, descer e tirar.
///
/// O "…" fica por cima do botão da linha (e não dentro): um `Menu` dentro do
/// rótulo de um `Button` não recebe o toque.
struct LinhaComMenu: View {
    let exercicio: Exercicio
    let feito: Bool
    let escolhas: EscolhasStore
    /// Preenchido só na tela da lista.
    var naLista: PosicaoNaLista?
    let aoAbrir: () -> Void

    @State private var pedeNome = false

    var body: some View {
        Button(action: aoAbrir) {
            LinhaDeExercicio(exercicio: exercicio, feito: feito, comMenu: true)
        }
        .buttonStyle(CartaoTocavel())
        .overlay(alignment: .trailing) {
            MenuDoExercicio(exercicio: exercicio, escolhas: escolhas, naLista: naLista,
                            aoCriarLista: { pedeNome = true })
        }
        .pedirNomeDaLista(titulo: "Nova lista", aberto: $pedeNome) { nome in
            escolhas.criarLista(nome: nome, com: exercicio.id)
        }
    }
}

/// Onde o exercício está na lista aberta: os vizinhos são os da tela.
struct PosicaoNaLista {
    let lista: UUID
    let anterior: String?
    let seguinte: String?
}

private struct MenuDoExercicio: View {
    let exercicio: Exercicio
    let escolhas: EscolhasStore
    let naLista: PosicaoNaLista?
    let aoCriarLista: () -> Void

    @Environment(\.openURL) private var abrirLink

    var body: some View {
        Menu {
            Button("Ver vídeo", systemImage: "play.rectangle") {
                abrirLink(exercicio.linkDoVideo)
            }
            if let naLista {
                botoesDaLista(naLista)
            } else {
                menuDeListas
                botaoDeOcultar
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Tema.textoSecundario)
                .frame(width: 48, height: 60)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Opções de \(exercicio.nome)")
    }

    @ViewBuilder
    private func botoesDaLista(_ posicao: PosicaoNaLista) -> some View {
        if let anterior = posicao.anterior {
            Button("Subir", systemImage: "arrow.up") { trocar(com: anterior, posicao.lista) }
        }
        if let seguinte = posicao.seguinte {
            Button("Descer", systemImage: "arrow.down") { trocar(com: seguinte, posicao.lista) }
        }
        Button("Tirar da lista", systemImage: "minus.circle", role: .destructive) {
            withAnimation(Tema.mola) {
                escolhas.mudar { $0.alternar(exercicio.id, naLista: posicao.lista) }
            }
        }
    }

    private func trocar(com vizinho: String, _ lista: UUID) {
        withAnimation(Tema.mola) {
            escolhas.mudar { $0.trocar(exercicio.id, com: vizinho, naLista: lista) }
        }
    }

    private var menuDeListas: some View {
        Menu("Adicionar à lista", systemImage: "text.badge.plus") {
            ForEach(escolhas.escolhas.listas) { lista in
                Button {
                    escolhas.mudar { $0.alternar(exercicio.id, naLista: lista.id) }
                } label: {
                    if lista.exercicios.contains(exercicio.id) {
                        Label(lista.nome, systemImage: "checkmark")
                    } else {
                        Text(lista.nome)
                    }
                }
            }
            Button("Nova lista…", systemImage: "plus", action: aoCriarLista)
        }
    }

    private var botaoDeOcultar: some View {
        Button("Ocultar exercício", systemImage: "eye.slash") {
            withAnimation(Tema.mola) { escolhas.mudar { $0.ocultar([exercicio.id]) } }
        }
    }
}

extension View {
    /// O alerta com um campo de texto para dar nome à lista.
    func pedirNomeDaLista(titulo: String, aberto: Binding<Bool>, nomeAtual: String = "",
                          acao: @escaping (String) -> Void) -> some View {
        modifier(AlertaDeNome(titulo: titulo, aberto: aberto, nomeAtual: nomeAtual, acao: acao))
    }
}

private struct AlertaDeNome: ViewModifier {
    let titulo: String
    @Binding var aberto: Bool
    let nomeAtual: String
    let acao: (String) -> Void

    @State private var nome = ""

    func body(content: Content) -> some View {
        content
            .onChange(of: aberto) { _, abriu in
                if abriu { nome = nomeAtual }
            }
            .alert(titulo, isPresented: $aberto) {
                TextField("Ex.: Treino A", text: $nome)
                Button("Salvar") { acao(nome) }
                Button("Cancelar", role: .cancel) {}
            }
    }
}
