import SwiftUI
import TreinoCore

/// Os exercícios de um cartão (Peito, Pernas...): título grande, filtro por
/// equipamento em chips roláveis e linhas em cartão.
///
/// É uma tela empilhada na rota da aba "Treinar" (o `InicioView` faz o
/// `rota.append(grupo)`), então não tem `NavigationStack` próprio: o voltar é o
/// botão do topo. O ✓ dourado sai na linha do exercício já feito hoje.
struct ListaDoGrupoView: View {
    let grupo: GrupoDoApp
    let catalog: Catalogo
    let historico: HistoricoStore
    let preferencias: PreferenciasStore

    @Environment(\.dismiss) private var voltar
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

    private var feitos: Set<String> { historico.feitosHojeIDs() }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tema.grade * 2) {
                Button {
                    voltar()
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(BotaoDeIcone())
                .accessibilityLabel("Voltar")
                CabecalhoDoGrupo(grupo: grupo, total: exercicios.count)
                FiltroDeEquipamentos(equipamentos: equipamentosDoGrupo, selecionado: $equipamento)
                ForEach(filtrados) { exercicio in
                    Button {
                        exercicioAberto = exercicio
                    } label: {
                        LinhaDeExercicio(exercicio: exercicio, feito: feitos.contains(exercicio.id))
                    }
                    .buttonStyle(CartaoTocavel())
                }
                if filtrados.isEmpty {
                    NadaNoFiltro()
                }
            }
            .padding(.horizontal, Tema.margem)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .fundoDeTela()
        .toolbar(.hidden, for: .navigationBar)
        .background(alignment: .top) { Brilho(opacidade: 0.08) }
        .fullScreenCover(item: $exercicioAberto) { exercicio in
            ExercicioView(exercicio: exercicio, historico: historico,
                          preferencias: preferencias,
                          sessao: ModoCaptura.sessao(),
                          mostraRealizado: ModoCaptura.mostraRealizado)
        }
    }
}

/// O quadradinho do grupo, o nome grande e a contagem.
private struct CabecalhoDoGrupo: View {
    let grupo: GrupoDoApp
    let total: Int

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            QuadradoDeIcone(simbolo: GrupoVisual.simbolo(grupo),
                            cor: GrupoVisual.corDoGrupo(grupo), lado: 48, fonte: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(grupo.nome)
                    .font(.system(size: 34, weight: .bold))
                    .tracking(-0.6)
                    .foregroundStyle(Tema.texto)
                Text(Formatacao.contagem(total, singular: "exercício", plural: "exercícios"))
                    .font(.system(size: 13, weight: .medium))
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
        VStack(spacing: 8) {
            Image(systemName: "slider.horizontal.3")
                .font(.title2)
                .foregroundStyle(Tema.textoTerciario)
            Text("Nada com esse filtro")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Tema.texto)
            Text("Volte em Todos para ver o grupo inteiro.")
                .font(.subheadline)
                .foregroundStyle(Tema.textoSecundario)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}