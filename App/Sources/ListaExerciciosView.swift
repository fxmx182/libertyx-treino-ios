import SwiftUI
import TreinoCore

/// Lista de exercícios: busca, chips por grupo muscular e ida ao detalhe.
struct ListaExerciciosView: View {
    let catalogo: CatalogoStore
    @State private var texto = ""
    @State private var grupo: GrupoMuscular?

    var body: some View {
        NavigationStack {
            Group {
                if let erro = catalogo.erro {
                    ContentUnavailableView("Não deu para carregar",
                                           systemImage: "exclamationmark.triangle",
                                           description: Text(erro))
                } else if let catalogoDoBundle = catalogo.catalogo {
                    lista(catalogoDoBundle)
                } else {
                    ProgressView()
                        .task { catalogo.carregarSePrecisar() }
                }
            }
            .navigationTitle("Exercícios")
            .searchable(text: $texto, prompt: "Buscar exercício")
        }
    }

    private func lista(_ catalogo: Catalogo) -> some View {
        let resultados = catalogo.buscar(texto: texto, grupo: grupo)
        return List {
            Section {
                ForEach(resultados) { exercicio in
                    NavigationLink {
                        DetalheExercicioView(exercicio: exercicio)
                    } label: {
                        LinhaExercicio(exercicio: exercicio)
                    }
                }
            } header: {
                BarraDeFiltros(grupo: $grupo)
            }
        }
        .overlay {
            if resultados.isEmpty {
                ContentUnavailableView.search(text: texto)
            }
        }
    }
}

/// Chips roláveis: "Todos" + cada grupo muscular.
private struct BarraDeFiltros: View {
    @Binding var grupo: GrupoMuscular?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Chip(titulo: "Todos", selecionado: grupo == nil) { grupo = nil }
                ForEach(GrupoMuscular.allCases, id: \.self) { musculo in
                    Chip(titulo: musculo.nome, selecionado: grupo == musculo) {
                        grupo = grupo == musculo ? nil : musculo
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 4)
        }
    }
}

private struct Chip: View {
    let titulo: String
    let selecionado: Bool
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Text(titulo)
                .font(.subheadline)
                .padding(.vertical, 6)
                .padding(.horizontal, 12)
                .background(selecionado ? Color.accentColor.opacity(0.25)
                                        : Color.secondary.opacity(0.12), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Nome, músculos primários e equipamentos de cada exercício.
private struct LinhaExercicio: View {
    let exercicio: Exercicio

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(exercicio.nome).font(.headline)
            Text("Primários: " + nomes(exercicio.musculosPrimarios))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Equipamentos: " + nomes(exercicio.equipamentos))
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}

private func nomes(_ grupos: [GrupoMuscular]) -> String {
    grupos.isEmpty ? "nenhum" : grupos.map(\.nome).joined(separator: ", ")
}

private func nomes(_ equipamentos: [Equipamento]) -> String {
    equipamentos.isEmpty ? "nenhum" : equipamentos.map(\.nome).joined(separator: ", ")
}