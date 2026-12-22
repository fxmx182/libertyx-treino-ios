import SwiftUI
import TreinoCore

/// Aba "Treinar": a data em versalete, "Bom dia, Mauricio", o cartão da semana,
/// a busca no catálogo inteiro e a grade 2 colunas de grupos.
///
/// A rota vem do `TreinoApp` (para a barra de abas saber quando some) e o grupo
/// aberto entra nela por `rota.append(...)`.
struct InicioView: View {
    let catalogo: CatalogoStore
    let historico: HistoricoStore
    let preferencias: PreferenciasStore
    let perfil: PerfilStore
    let escolhas: EscolhasStore
    @Binding var rota: NavigationPath

    @State private var busca = ""
    /// O exercício aberto pela busca (a tela do exercício vem por cima).
    @State private var exercicioAberto: Exercicio?

    var body: some View {
        NavigationStack(path: $rota) {
            Group {
                if let erro = catalogo.erro {
                    ContentUnavailableView("Não deu para carregar",
                                           systemImage: "exclamationmark.triangle",
                                           description: Text(erro))
                } else if let catalog = catalogo.catalogo {
                    conteudo(catalog)
                } else {
                    ProgressView()
                        .tint(Tema.ouro)
                        .task { catalogo.carregarSePrecisar() }
                }
            }
            .fundoDeTela()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func conteudo(_ catalog: Catalogo) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tema.grade * 3) {
                Cabecalho(perfil: perfil)
                CartaoDeSemana(historico: historico)
                CampoDeBusca(texto: $busca)
                if busca.trimmingCharacters(in: .whitespaces).isEmpty {
                    SecaoDeListas(catalog: catalog, historico: historico,
                                  escolhas: escolhas, rota: $rota)
                    SecaoDeGrupos(catalog: catalog, escolhas: escolhas, rota: $rota)
                } else {
                    ResultadosDeBusca(catalog: catalog, texto: busca, escolhas: escolhas,
                                      feitos: historico.feitosHojeIDs(),
                                      aoAbrir: { exercicioAberto = $0 })
                }
            }
            .padding(.horizontal, Tema.margem)
            .padding(.top, 16)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
        .background(alignment: .top) { Brilho(opacidade: 0.10) }
        .navigationDestination(for: GrupoDoApp.self) { grupo in
            ListaDoGrupoView(grupo: grupo, catalog: catalog, historico: historico,
                             preferencias: preferencias, escolhas: escolhas)
        }
        .navigationDestination(for: RotaDaLista.self) { rota in
            ListaDoUsuarioView(id: rota.id, catalog: catalog, historico: historico,
                               preferencias: preferencias, escolhas: escolhas)
        }
        .fullScreenCover(item: $exercicioAberto) { exercicio in
            ExercicioView(exercicio: exercicio, historico: historico,
                          preferencias: preferencias,
                          sessao: ModoCaptura.sessao(),
                          mostraRealizado: ModoCaptura.mostraRealizado)
        }
        .onAppear { exercicioDaCapturaNoCatalogo(catalog) }
    }

    /// No modo captura, a tela pedida já abre o exercício por cima.
    private func exercicioDaCapturaNoCatalogo(_ catalog: Catalogo) {
        if let exercicio = ModoCaptura.exercicio(catalog) { exercicioAberto = exercicio }
    }
}

/// A data em versalete e a saudação com o nome do perfil: "Bom dia, Mauricio".
private struct Cabecalho: View {
    let perfil: PerfilStore

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Versalete(texto: Formatacao.dataCurta(Date()))
            TituloGrande(texto: Formatacao.saudacaoComNome(perfil.perfil.nome))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A busca do catálogo inteiro (o texto ignora acento, no Core). Também é a da
/// folha `EscolherExerciciosView`.
struct CampoDeBusca: View {
    @Binding var texto: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Tema.textoSecundario)
            TextField("Buscar exercício", text: $texto)
                .textFieldStyle(.plain)
                .font(.subheadline)
                .foregroundStyle(Tema.texto)
            if !texto.isEmpty {
                Button {
                    texto = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(Tema.textoTerciario)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .cartaoLX()
    }
}

/// "GRUPOS" e a grade 2 colunas de cartões.
private struct SecaoDeGrupos: View {
    let catalog: Catalogo
    let escolhas: EscolhasStore
    @Binding var rota: NavigationPath

    private let colunas = [GridItem(.flexible(), spacing: 12),
                           GridItem(.flexible(), spacing: 12)]

    /// Um item por cartão, com `id` próprio (a tupla do Core não serve de `id`).
    private struct ItemDeGrupo: Identifiable {
        let grupo: GrupoDoApp
        let total: Int
        var id: String { grupo.id }
    }

    private var itens: [ItemDeGrupo] {
        GrupoDoApp.allCases.map { grupo in
            ItemDeGrupo(grupo: grupo, total: escolhas.escolhas
                .visiveis(catalog.exerciciosDo(grupo: grupo)).count)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Versalete(texto: "Grupos")
            LazyVGrid(columns: colunas, spacing: 12) {
                ForEach(itens) { item in
                    Button {
                        rota.append(item.grupo)
                    } label: {
                        CartaoDeGrupo(grupo: item.grupo, total: item.total)
                    }
                    .buttonStyle(CartaoTocavel())
                }
            }
        }
    }
}

/// Os resultados da busca: as mesmas linhas da lista do grupo.
private struct ResultadosDeBusca: View {
    let catalog: Catalogo
    let texto: String
    let escolhas: EscolhasStore
    let feitos: Set<String>
    let aoAbrir: (Exercicio) -> Void

    var body: some View {
        let achados = catalog.buscar(texto: texto)
        let resultados = escolhas.escolhas.visiveis(achados)
        let ocultos = achados.count - resultados.count
        VStack(alignment: .leading, spacing: 12) {
            Versalete(texto: Formatacao.contagem(resultados.count,
                                                 singular: "resultado", plural: "resultados"))
            ForEach(resultados) { exercicio in
                LinhaComMenu(exercicio: exercicio, feito: feitos.contains(exercicio.id),
                             escolhas: escolhas, aoAbrir: { aoAbrir(exercicio) })
            }
            if ocultos > 0 {
                Text("Mais " + Formatacao.contagem(ocultos, singular: "exercício oculto",
                                                   plural: "exercícios ocultos")
                     + ". Para trazer de volta, abra o grupo dele.")
                    .font(.footnote)
                    .foregroundStyle(Tema.textoSecundario)
            } else if resultados.isEmpty {
                ContentUnavailableView.search(text: texto)
                    .foregroundStyle(Tema.textoSecundario)
            }
        }
    }
}