import SwiftUI
import TreinoCore

/// Os exercícios de um cartão (Peito, Pernas...): linhas em cartão, filtro por
/// equipamento em chips roláveis e o ✓ dourado no que já foi feito hoje.
///
/// Tocar numa linha abre a tela do exercício por cima da lista (tela cheia), e o
/// ✓ aparece quando a pessoa conclui.
struct ListaDoGrupoView: View {
    let grupo: GrupoDoApp
    let catalog: Catalogo
    let historico: HistoricoStore
    let preferencias: PreferenciasStore

    @State private var equipamento: Equipamento?
    @State private var exercicioAberto: Exercicio?

    private var exercicios: [Exercicio] { catalog.exerciciosDo(grupo: grupo) }

    private var filtrados: [Exercicio] {
        guard let equipamento else { return exercicios }
        return exercicios.filter { $0.equipamentos.contains(equipamento) }
    }

    /// Os equipamentos que aparecem no grupo, na ordem do Core.
    private var equipamentosDoGrupo: [Equipamento] {
        let usados = Set(exercicios.flatMap(\.equipamentos))
        return Equipamento.allCases.filter { usados.contains($0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    CabecalhoDoGrupo(grupo: grupo, total: exercicios.count)
                    FiltroDeEquipamentos(equipamentos: equipamentosDoGrupo, selecionado: $equipamento)
                    ForEach(filtrados) { exercicio in
                        Button {
                            exercicioAberto = exercicio
                        } label: {
                            LinhaDeExercicio(exercicio: exercicio,
                                             feito: historico.feitosHojeIDs().contains(exercicio.id))
                        }
                        .buttonStyle(.plain)
                    }
                    if filtrados.isEmpty {
                        NadaNoFiltro()
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .fundoDeTela()
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $exercicioAberto) { exercicio in
                ExercicioView(exercicio: exercicio, historico: historico,
                              preferencias: preferencias)
            }
        }
    }
}

/// Ícone colorido do grupo, nome e a contagem de exercícios.
private struct CabecalhoDoGrupo: View {
    let grupo: GrupoDoApp
    let total: Int

    var body: some View {
        let cor = GrupoVisual.corDoGrupo(grupo)
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(cor.opacity(0.18))
                Image(systemName: GrupoVisual.simbolo(grupo))
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(cor)
            }
            .frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(grupo.nome)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Tema.texto)
                Text(Formatacao.contagem(total, singular: "exercício", plural: "exercícios"))
                    .font(.subheadline)
                    .foregroundStyle(Tema.textoSecundario)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Chips roláveis: "Todos" e um por equipamento do grupo.
private struct FiltroDeEquipamentos: View {
    let equipamentos: [Equipamento]
    @Binding var selecionado: Equipamento?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Chip(titulo: "Todos", selecionado: selecionado == nil) {
                    selecionado = nil
                }
                ForEach(equipamentos, id: \.self) { item in
                    Chip(titulo: item.nome, selecionado: selecionado == item) {
                        selecionado = item
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }
}

/// Quando o filtro deixa a lista sem exercício.
private struct NadaNoFiltro: View {
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "slider.horizontal.3")
                .font(.title)
                .foregroundStyle(Tema.textoSecundario)
            Text("Nada com esse filtro")
                .font(.headline)
                .foregroundStyle(Tema.texto)
            Text("Volte em Todos para ver o grupo inteiro.")
                .font(.subheadline)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}