import SwiftUI
import TreinoCore

/// Aba "Treinar": saudação pela hora, cartão "Hoje" em ouro, busca no catálogo
/// inteiro e a grade 2 colunas de cartões por grupo.
struct InicioView: View {
    let catalogo: CatalogoStore
    let historico: HistoricoStore
    let preferencias: PreferenciasStore

    @State private var busca = ""
    /// O exercício aberto pela busca (a tela do exercício vem por cima).
    @State private var exercicioAberto: Exercicio?

    var body: some View {
        NavigationStack {
            Group {
                if let erro = catalogo.erro {
                    ContentUnavailableView("Não deu para carregar",
                                           systemImage: "exclamationmark.triangle",
                                           description: Text(erro))
                } else if let catalog = catalogo.catalogo {
                    conteudo(catalog)
                } else {
                    ProgressView()
                        .task { catalogo.carregarSePrecisar() }
                }
            }
            .fundoDeTela()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func conteudo(_ catalog: Catalogo) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Cabecalho()
                CartaoDeHoje(historico: historico)
                CampoDeBusca(texto: $busca)
                if busca.trimmingCharacters(in: .whitespaces).isEmpty {
                    GradeDeGrupos(catalog: catalog, historico: historico, preferencias: preferencias)
                } else {
                    ResultadosDeBusca(catalog: catalog, texto: busca,
                                      aoAbrir: { exercicioAberto = $0 })
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.visible)
        .fullScreenCover(item: $exercicioAberto) { exercicio in
            ExercicioView(exercicio: exercicio, historico: historico,
                          preferencias: preferencias)
        }
    }
}

/// Saudação pela hora + data por extenso.
private struct Cabecalho: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Formatacao.saudacao())
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(Tema.texto)
            Text(Formatacao.data(Date()))
                .font(.subheadline)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Busca que filtra o catálogo inteiro (o texto ignora acento, no Core).
private struct CampoDeBusca: View {
    @Binding var texto: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Tema.textoSecundario)
            TextField("Buscar exercício", text: $texto)
                .textFieldStyle(.plain)
                .foregroundStyle(Tema.texto)
            if !texto.isEmpty {
                Button {
                    texto = ""
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Tema.textoSecundario)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .cartao()
    }
}

/// Grade 2 colunas: um cartão por grupo, com a contagem de exercícios.
private struct GradeDeGrupos: View {
    let catalog: Catalogo
    let historico: HistoricoStore
    let preferencias: PreferenciasStore

    private let colunas = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    /// Um item por cartão, com `id` próprio (tupla do Core não serve de `id`).
    private struct ItemDeGrupo: Identifiable {
        let grupo: GrupoDoApp
        let total: Int
        var id: String { grupo.id }
    }

    private var itens: [ItemDeGrupo] {
        catalog.contagemPorGrupo().map { ItemDeGrupo(grupo: $0.grupo, total: $0.total) }
    }

    var body: some View {
        LazyVGrid(columns: colunas, spacing: 12) {
            ForEach(itens) { item in
                NavigationLink {
                    ListaDoGrupoView(grupo: item.grupo, catalog: catalog,
                                     historico: historico, preferencias: preferencias)
                } label: {
                    CartaoDeGrupo(grupo: item.grupo, total: item.total)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Os resultados da busca: linhas de exercício (mesma linha da lista do grupo).
private struct ResultadosDeBusca: View {
    let catalog: Catalogo
    let texto: String
    let aoAbrir: (Exercicio) -> Void

    var body: some View {
        let resultados = catalog.buscar(texto: texto)
        VStack(alignment: .leading, spacing: 10) {
            Text(Formatacao.contagem(resultados.count, singular: "exercício", plural: "exercícios"))
                .font(.footnote)
                .foregroundStyle(Tema.textoSecundario)
            ForEach(resultados) { exercicio in
                Button {
                    aoAbrir(exercicio)
                } label: {
                    LinhaDeExercicio(exercicio: exercicio)
                }
                .buttonStyle(.plain)
            }
            if resultados.isEmpty {
                ContentUnavailableView.search(text: texto)
                    .foregroundStyle(Tema.textoSecundario)
            }
        }
    }
}