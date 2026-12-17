import SwiftUI
import UIKit
import TreinoCore

/// A tela do exercício: anel, fileira de séries, registro opcional, botão
/// principal, "Como fazer" e o "Exercício realizado" por cima.
///
/// O tempo vem do relógio, nunca de um contador: o `TimelineView` desenha o anel a
/// cada 0,25 s e é ele quem chama `sessao.atualizar(em:)` quando o descanso chega
/// ao fim — assim o descanso continua certo mesmo com o app em segundo plano. As
/// ações dos botões estão em `AcoesDoExercicio.swift`.
/// Os estados que as ações mexem (`AcoesDoExercicio.swift`) são `internal` — sem
/// `private` — porque a `extension` que os usa está em outro arquivo.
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
    /// Pulso quando o descanso acaba (o anel e a bolinha da série).
    @State var pulso = false

    /// A sessão nasce aqui com `inicio: .now` (o tempo total conta a 1ª série).
    init(exercicio: Exercicio, historico: HistoricoStore, preferencias: PreferenciasStore) {
        self.exercicio = exercicio
        self.historico = historico
        self.preferencias = preferencias
        _sessao = State(initialValue: Self.sessaoNovas(exercicio: exercicio,
                                                       preferencias: preferencias))
        let sugestao = SugestaoDeSeries.de(anterior: nil,
                                           historico: historico.ultimoRegistro(de: exercicio.id))
        _repeticoes = State(initialValue: Formatacao.repeticoesParaCampo(sugestao.repeticoes))
        _peso = State(initialValue: Formatacao.pesoParaCampo(sugestao.peso))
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
            BarraDoTopo(aoVoltar: { perguntaSair = true }, aoGuia: { mostraGuia = true },
                        aoDesfazer: desfazerUltimaSerie, aoRecomecar: recomecar)
            CabecalhoDoExercicio(exercicio: exercicio, totalDeSeries: sessao.totalDeSeries)
            anel
            if sessao.fase == .descansando {
                BotoesDeDescanso(acaoMenos: { ajustar(-15) }, acaoPular: pular, acaoMais: { ajustar(15) })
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
        .padding(.horizontal)
        .padding(.bottom, 14)
        .fundoDeTela()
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
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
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
                               totalDeSeries: sessao.totalDeSeries, faixa: exercicio.repeticoes,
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
            Button("Concluir série \(sessao.serieAtual)", action: concluirSerie)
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

/// Voltar (pergunta antes de sair), "Como fazer" e o menu `…` de desfazer.
private struct BarraDoTopo: View {
    let aoVoltar: () -> Void
    let aoGuia: () -> Void
    let aoDesfazer: () -> Void
    let aoRecomecar: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            BotaoDeIcone(simbolo: "chevron.left", rotulo: "Voltar", acao: aoVoltar)
            Spacer()
            BotaoDeIcone(simbolo: "info.circle", rotulo: "Como fazer", acao: aoGuia)
            Menu {
                Button("Desfazer última série", action: aoDesfazer)
                Button("Recomeçar", role: .destructive, action: aoRecomecar)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Tema.ouroClaro)
                    .frame(width: 36, height: 36)
                    .background(Color.white.opacity(0.07), in: Circle())
            }
            .accessibilityLabel("Mais opções")
        }
    }
}

/// O círculo de ícone pequeno do topo.
private struct BotaoDeIcone: View {
    let simbolo: String
    let rotulo: String
    let acao: () -> Void

    var body: some View {
        Button(action: acao) {
            Image(systemName: simbolo)
                .font(.body.weight(.semibold))
                .foregroundStyle(Tema.ouroClaro)
                .frame(width: 36, height: 36)
                .background(Color.white.opacity(0.07), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(rotulo)
    }
}