import SwiftUI
import TreinoCore

/// O que os botões da `ExercicioView` fazem: mexer na sessão, avisar o sistema e
/// guardar o registro. As funções são `internal` (não `private`) porque o arquivo
/// que as chama é outro.
extension ExercicioView {
    /// A série em curso acaba: entra no descanso (ou termina o exercício).
    func concluirSerie() {
        fecharTeclado()
        sessao.concluirSerie(repeticoes: Formatacao.inteiroDoCampo(repeticoes),
                             peso: Formatacao.decimalDoCampo(peso), em: Date())
        usarSugestao()
        // Só há descanso quando a série não foi a última.
        if let fim = sessao.fimDoDescanso {
            NotificacaoDeDescanso.pedirPermissao()
            NotificacaoDeDescanso.agendar(fimDoDescanso: fim,
                                          serie: sessao.series.count + 1,
                                          total: sessao.totalDeSeries,
                                          comSom: preferencias.preferencias.som)
        }
        encerrarSeTerminou()
    }

    func pular() {
        NotificacaoDeDescanso.cancelar()
        sessao.pularDescanso(em: Date())
    }

    /// "+15"/"−15": a notificação antiga sai e outra sai com o novo fim.
    func ajustar(_ segundos: TimeInterval) {
        NotificacaoDeDescanso.cancelar()
        sessao.ajustarDescanso(segundos: segundos, em: Date())
        if let fim = sessao.fimDoDescanso {
            NotificacaoDeDescanso.agendar(fimDoDescanso: fim,
                                          serie: sessao.series.count + 1,
                                          total: sessao.totalDeSeries,
                                          comSom: preferencias.preferencias.som)
        }
    }

    func mudarTotal(_ novoTotal: Int) {
        sessao.mudarTotalDeSeries(novoTotal, em: Date())
        encerrarSeTerminou()
    }

    func desfazerUltimaSerie() {
        NotificacaoDeDescanso.cancelar()
        sessao.desfazerUltimaSerie(em: Date())
        telaRealizado = false
        usarSugestao()
    }

    /// "Recomeçar": sessão de novo, do zero, com o descanso e as séries dos ajustes.
    func recomecar() {
        NotificacaoDeDescanso.cancelar()
        sessao = Self.sessaoNovas(exercicio: exercicio, preferencias: preferencias)
        telaRealizado = false
        usarSugestao()
    }

    func fazerMaisUmaSerie() {
        sessao.fazerMaisUmaSerie(em: Date())
        telaRealizado = false
    }

    /// "Concluir": grava o registro no histórico e volta para a lista.
    func salvarESair() {
        historico.adicionar(RegistroDeExercicio(sessao: sessao, nome: exercicio.nome))
        fechar()
    }

    func sair() {
        NotificacaoDeDescanso.cancelar()
        fechar()
    }

    /// Terminou (última série ou total reduzido): avisa o sistema e abre a tela cheia.
    func encerrarSeTerminou() {
        guard sessao.exercicioTerminado else { return }
        NotificacaoDeDescanso.cancelar()
        telaRealizado = true
    }

    /// Os campos passam a sugerir a série que acabou de sair.
    func usarSugestao() {
        let sugestao = SugestaoDeSeries.daSessao(sessao,
                                                historico: historico.ultimoRegistro(de: exercicio.id))
        repeticoes = Formatacao.repeticoesParaCampo(sugestao.repeticoes)
        peso = Formatacao.pesoParaCampo(sugestao.peso)
    }

    /// O tique: se o descanso acabou sozinho, avisa e dá o pulso de volta.
    func tique() {
        let antes = sessao.fase
        sessao.atualizar(em: Date())
        guard antes == .descansando, sessao.fase == .emSerie else { return }
        NotificacaoDeDescanso.cancelarSoANotificacao()
        // Com o bipe agendado, ele é o som; o clique do sistema só sem ele.
        AvisosDeDescanso.fimDoDescanso(vibrar: preferencias.preferencias.vibracao,
                                      tocar: preferencias.preferencias.som && !SomDoDescanso.ativo)
        pulso = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { pulso = false }
    }
}