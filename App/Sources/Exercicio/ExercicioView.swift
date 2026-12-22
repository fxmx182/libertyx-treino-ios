import SwiftUI
import UIKit
import TreinoCore

/// A tela do exercício: barra de topo leve, nome, anel de 280 pt, fileira de
/// séries, registro sem teclado, botão principal e o "Realizado" por cima.
///
/// O tempo vem do relógio, nunca de um contador: o `TimelineView` desenha o anel a
/// cada 0,25 s e é ele quem chama `sessao.atualizar(em:)` quando o descanso chega
/// ao fim — assim o descanso continua certo mesmo com o app em segundo plano. As
/// ações dos botões estão em `AcoesDoExercicio.swift`.
/// Os estados que as ações mexem são `internal` (sem `private`): a `extension` que
/// os usa está em outro arquivo.
struct ExercicioView: View {
    let exercicio: Exercicio
    let historico: HistoricoStore
    let preferencias: PreferenciasStore

    @Environment(\.dismiss) var fechar
    @State var sessao: SessaoDeExercicio
    @State var repeticoes = ""
    @State var peso = ""
    @State private var mostraGuia = false
    @State private var perguntaSair = false
    @State var telaRealizado = false
    /// Pulso quando o descanso acaba (o anel e a pílula da série).
    @State var pulso = false

    /// `sessao` e `mostraRealizado` só vêm preenchidos no modo captura: uma sessão
    /// pronta e a tela do "Realizado" já abertas. No app normal ficam `nil`/`false`.
    init(exercicio: Exercicio, historico: HistoricoStore, preferencias: PreferenciasStore,
         sessao: SessaoDeExercicio? = nil, mostraRealizado: Bool = false) {
        self.exercicio = exercicio
        self.historico = historico
        self.preferencias = preferencias
        _sessao = State(initialValue: sessao
            ?? Self.sessaoNovas(exercicio: exercicio, preferencias: preferencias))
        let sugestao = SugestaoDeSeries.de(anterior: nil,
                                           historico: historico.ultimoRegistro(de: exercicio.id))
        _repeticoes = State(initialValue: Formatacao.repeticoesParaCampo(sugestao.repeticoes))
        _peso = State(initialValue: Formatacao.pesoParaCampo(sugestao.peso))
        _telaRealizado = State(initialValue: mostraRealizado)
    }

    /// A sessão do começo (e do "Recomeçar"): `inicio: .now` conta o tempo total.
    static func sessaoNovas(exercicio: Exercicio,
                            preferencias: PreferenciasStore) -> SessaoDeExercicio {
        return SessaoDeExercicio(exercicioID: exercicio.id,
                                 totalDeSeries: preferencias.preferencias.seriesPadrao
                                     ?? exercicio.seriesPadrao,
                                 descanso: preferencias.preferencias.descansoPadrao,
                                 inicio: Date())
    }

    var body: some View {
        VStack(spacing: 16) {
            BarraDoTopo(nome: exercicio.nome, aoVoltar: { perguntaSair = true },
                        aoGuia: { mostraGuia = true }, aoDesfazer: desfazerUltimaSerie,
                        aoRecomecar: recomecar)
            CabecalhoDoExercicio(exercicio: exercicio)
            anel
            if sessao.fase == .descansando {
                BotoesDeDescanso(acaoMenos: { ajustar(-15) }, acaoPular: pular,
                                 acaoMais: { ajustar(15) })
            }
            FileiraDeSeries(totalDeSeries: sessao.totalDeSeries,
                            seriesFeitas: sessao.series.count,
                            serieAtual: sessao.serieAtual,
                            pulsando: pulso && sessao.fase == .emSerie,
                            mudarTotal: mudarTotal)
            CampoDeRegistro(repeticoes: $repeticoes, peso: $peso,
                            ehTempo: exercicio.tipo == .tempo)
            Spacer(minLength: 8)
            botaoPrincipal
        }
        .padding(.horizontal, Tema.margem)
        .padding(.top, 8)
        .padding(.bottom, 16)
        .fundoDeTela()
        .background(alignment: .top) { Brilho(opacidade: 0.10) }
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog("Sair do exercício?", isPresented: $perguntaSair,
                            titleVisibility: .visible) {
            Button("Sair", role: .destructive) { sair() }
            Button("Continuar", role: .cancel) {}
        } message: {
            Text("As séries feitas não serão salvas.")
        }
        .sheet(isPresented: $mostraGuia) {
            DetalheExercicioView(exercicio: exercicio)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $telaRealizado) {
            TelaRealizado(exercicio: exercicio, resumo: sessao.resumo,
                          podeMaisUmaSerie: sessao.podeMaisUmaSerie,
                          concluir: salvarESair, maisUmaSerie: fazerMaisUmaSerie)
        }
        // Tela acesa enquanto a pessoa treina; ao sair, volta ao normal.
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            if ModoCaptura.mostraGuia { mostraGuia = true }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            NotificacaoDeDescanso.cancelar()
        }
    }

    /// O anel, desenhado a cada 0,25 s pelo `TimelineView`.
    private var anel: some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { quadro in
            anelNoTempo(quadro.date)
        }
    }

    /// Desenha o anel no tempo do quadro. Quando o descanso chega ao fim, o tique
    /// devolve a sessão para a série — o relógio é a fonte do tempo, não um contador.
    ///
    /// O tique sai na próxima volta do run loop: mexer no `@State` enquanto o SwiftUI
    /// monta a tela dá "undefined behavior". Ele é de graça — `atualizar(em:)` é um
    /// nada quando a sessão já voltou para a série.
    private func anelNoTempo(_ agora: Date) -> some View {
        if sessao.fase == .descansando, let fim = sessao.fimDoDescanso, agora >= fim {
            DispatchQueue.main.async { tique() }
        }
        return AnelDoExercicio(fase: sessao.fase, serieAtual: sessao.serieAtual,
                               totalDeSeries: sessao.totalDeSeries,
                               seriesFeitas: sessao.series.count,
                               faixa: exercicio.repeticoes,
                               ehTempo: exercicio.tipo == .tempo,
                               restante: sessao.restanteDoDescanso(em: agora),
                               fracaoDoRestante: fracaoDoDescanso(em: agora),
                               pulsando: pulso)
    }

    /// Quanto do descanso ainda resta (0...1); nil fora do descanso.
    private func fracaoDoDescanso(em agora: Date) -> Double? {
        guard let duracao = sessao.duracaoDoDescanso, duracao > 0 else { return nil }
        return min(1, max(0, sessao.restanteDoDescanso(em: agora) / duracao))
    }

    /// Em série, "Concluir série 2" (ouro); no descanso, "Pular descanso" (contorno).
    @ViewBuilder
    private var botaoPrincipal: some View {
        switch sessao.fase {
        case .emSerie:
            Button {
                concluirSerie()
            } label: {
                Label("Concluir série \(sessao.serieAtual)", systemImage: "checkmark")
            }
            .buttonStyle(BotaoOuro())
        case .descansando:
            Button("Pular descanso", action: pular)
                .buttonStyle(BotaoDeContorno())
        case .realizado:
            EmptyView()
        }
    }

    // MARK: - O que os botões fazem

    /// Os botões mexem na sessão e no sistema (notificação, aviso); as funções
    /// ficam em `AcoesDoExercicio.swift` para o arquivo não crescer.
}

/// A barra de topo leve: voltar, o nome miúdo no meio, "Como fazer" e o "…".
private struct BarraDoTopo: View {
    let nome: String
    let aoVoltar: () -> Void
    let aoGuia: () -> Void
    let aoDesfazer: () -> Void
    let aoRecomecar: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: aoVoltar) {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(BotaoDeIcone())
            .accessibilityLabel("Voltar")

            Spacer(minLength: 8)
            Text(nome)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Tema.textoSecundario)
                .lineLimit(1)

            Spacer(minLength: 8)
            Button(action: aoGuia) {
                Image(systemName: "info.circle")
            }
            .buttonStyle(BotaoDeIcone())
            .accessibilityLabel("Como fazer")
            Menu {
                Button("Desfazer última série", action: aoDesfazer)
                Button("Recomeçar", role: .destructive, action: aoRecomecar)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Tema.textoSecundario)
                    .frame(width: 40, height: 40)
                    .background(Tema.cartao, in: Circle())
                    .overlay(Circle().stroke(Tema.linhaFina, lineWidth: Tema.tracoBorda))
            }
            .accessibilityLabel("Mais opções")
        }
    }
}