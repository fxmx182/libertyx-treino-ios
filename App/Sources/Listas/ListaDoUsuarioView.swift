import SwiftUI
import TreinoCore

/// Uma lista da pessoa: os exercícios na ordem dela, "Adicionar exercícios" e,
/// no "…" do topo, renomear e apagar. Empilhada na rota da aba "Treinar".
struct ListaDoUsuarioView: View {
    let id: UUID
    let catalog: Catalogo
    let historico: HistoricoStore
    let preferencias: PreferenciasStore
    let escolhas: EscolhasStore

    @Environment(\.dismiss) private var voltar
    @State private var exercicioAberto: Exercicio?
    @State private var escolhendo = false
    @State private var renomeando = false
    @State private var perguntaApagar = false

    /// `nil` só no instante entre apagar e a tela sair.
    private var lista: ListaDeExercicios? { escolhas.escolhas.lista(id) }

    private var exercicios: [Exercicio] {
        lista.map { catalog.exerciciosDa(lista: $0) } ?? []
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tema.grade * 2) {
                topo
                TituloGrande(texto: lista?.nome ?? "")
                if exercicios.isEmpty {
                    ListaVazia()
                }
                linhas
                Button {
                    escolhendo = true
                } label: {
                    Label("Adicionar exercícios", systemImage: "plus")
                }
                .buttonStyle(BotaoDeContorno())
                .padding(.top, 4)
            }
            .padding(.horizontal, Tema.margem)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .fundoDeTela()
        .toolbar(.hidden, for: .navigationBar)
        .background(alignment: .top) { Brilho(opacidade: 0.08) }
        .fullScreenCover(item: $exercicioAberto) { exercicio in
            ExercicioView(exercicio: exercicio, historico: historico, preferencias: preferencias)
        }
        .sheet(isPresented: $escolhendo) {
            EscolherExerciciosView(id: id, catalog: catalog, escolhas: escolhas)
        }
        .pedirNomeDaLista(titulo: "Renomear lista", aberto: $renomeando,
                          nomeAtual: lista?.nome ?? "") { nome in
            escolhas.mudar { $0.renomearLista(id, para: nome) }
        }
        .confirmationDialog("Apagar esta lista?", isPresented: $perguntaApagar,
                            titleVisibility: .visible) {
            Button("Apagar lista", role: .destructive) {
                voltar()
                escolhas.mudar { $0.apagarLista(id) }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Os exercícios e o seu histórico continuam no app.")
        }
        .onAppear { if ModoCaptura.mostraEscolher { escolhendo = true } }
    }

    private var topo: some View {
        HStack {
            Button {
                voltar()
            } label: {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(BotaoDeIcone())
            .accessibilityLabel("Voltar")
            Spacer()
            Menu {
                Button("Renomear", systemImage: "pencil") { renomeando = true }
                Button("Apagar lista", systemImage: "trash", role: .destructive) {
                    perguntaApagar = true
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Tema.textoSecundario)
                    .frame(width: 40, height: 40)
                    .background(Tema.cartao, in: Circle())
                    .overlay(Circle().stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
            }
            .accessibilityLabel("Opções da lista")
        }
    }

    private var linhas: some View {
        let naTela = exercicios
        let feitos = historico.feitosHojeIDs()
        return ForEach(Array(naTela.enumerated()), id: \.element.id) { indice, exercicio in
            LinhaComMenu(exercicio: exercicio, feito: feitos.contains(exercicio.id),
                         escolhas: escolhas,
                         naLista: PosicaoNaLista(
                            lista: id,
                            anterior: indice > 0 ? naTela[indice - 1].id : nil,
                            seguinte: indice + 1 < naTela.count ? naTela[indice + 1].id : nil),
                         aoAbrir: { exercicioAberto = exercicio })
        }
    }
}

private struct ListaVazia: View {
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "list.bullet")
                .font(.title2)
                .foregroundStyle(Tema.textoTerciario)
            Text("Lista vazia")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Tema.texto)
            Text("Toque em Adicionar exercícios e marque os que você faz.")
                .font(.subheadline)
                .foregroundStyle(Tema.textoSecundario)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}
