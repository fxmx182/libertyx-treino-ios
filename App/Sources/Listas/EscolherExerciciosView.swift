import SwiftUI
import TreinoCore

/// A folha de marcar os exercícios de uma lista: busca, um bloco por grupo e um
/// toque para pôr ou tirar. Cada toque já grava; "Pronto" só fecha.
struct EscolherExerciciosView: View {
    let id: UUID
    let catalog: Catalogo
    let escolhas: EscolhasStore

    @Environment(\.dismiss) private var fechar
    @State private var busca = ""

    private var marcados: Set<String> {
        Set(escolhas.escolhas.lista(id)?.exercicios ?? [])
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Text(Formatacao.contagem(marcados.count, singular: "escolhido", plural: "escolhidos"))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Tema.texto)
                    .numero()
                Spacer()
                Button("Pronto") { fechar() }
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Tema.ouro)
            }
            CampoDeBusca(texto: $busca)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 10) {
                    ForEach(GrupoDoApp.allCases) { grupo in
                        bloco(grupo)
                    }
                }
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .padding(.horizontal, Tema.margem)
        .padding(.top, 24)
        .fundoDeTela()
        .presentationDragIndicator(.visible)
    }

    /// Os ocultos ficam de fora, menos os que já estão na lista.
    @ViewBuilder
    private func bloco(_ grupo: GrupoDoApp) -> some View {
        let marcados = marcados
        let achados = Set(catalog.buscar(texto: busca).map(\.id))
        let doGrupo = catalog.exerciciosDo(grupo: grupo).filter {
            achados.contains($0.id)
                && (marcados.contains($0.id) || !escolhas.escolhas.estaOculto($0.id))
        }
        if !doGrupo.isEmpty {
            Versalete(texto: grupo.nome).padding(.top, 10)
            ForEach(doGrupo) { exercicio in
                LinhaDeMarcar(nome: exercicio.nome, marcado: marcados.contains(exercicio.id),
                              ligado: "checkmark.circle.fill", desligado: "circle") {
                    escolhas.mudar { $0.alternar(exercicio.id, naLista: id) }
                }
            }
        }
    }
}

/// Uma linha de um toque só: o nome e o símbolo do estado (✓ na lista, olho no
/// modo de ocultar).
struct LinhaDeMarcar: View {
    let nome: String
    let marcado: Bool
    let ligado: String
    let desligado: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            HStack(spacing: 12) {
                Text(nome)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(marcado ? Tema.texto : Tema.textoSecundario)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                Spacer(minLength: 8)
                Image(systemName: marcado ? ligado : desligado)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(marcado ? Tema.ouro : Tema.textoTerciario)
                    .frame(width: 30)
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 56)
            .cartaoLX()
        }
        .buttonStyle(CartaoTocavel())
        .accessibilityAddTraits(marcado ? .isSelected : [])
    }
}
