import Foundation
import Observation
import TreinoCore

/// A opção "Enviar treinos para o Saúde" (em `saude.json`) e a fila de envio.
///
/// O `TreinoApp` chama `sincronizar` quando o histórico muda e quando o app volta
/// à frente: o que falhou antes sai na próxima.
@MainActor
@Observable
final class SaudeStore {
    private(set) var envio = EnvioAoSaude()
    /// Por que não está enviando (nil quando está tudo certo).
    private(set) var erro: String?

    /// `nil` no modo captura (nada de disco nem de HealthKit).
    @ObservationIgnored private let arquivo: URL?
    @ObservationIgnored private let gravador = GravadorDoSaude()
    @ObservationIgnored private var enviando = false
    /// O pedido mais novo; os que chegam durante um envio se juntam aqui.
    @ObservationIgnored private var pedido: (historico: Historico, pesoKg: Double?)?

    /// O iPhone tem Saúde? No modo captura o cartão aparece sempre.
    var existe: Bool { arquivo == nil || GravadorDoSaude.existe }

    init(demonstracao: Bool = false) {
        arquivo = demonstracao
            ? nil : PastasDoApp.criar("LibertyXTreino").appendingPathComponent("saude.json")
        if let arquivo, let dados = try? Data(contentsOf: arquivo),
           let guardado = try? JSONDecoder().decode(EnvioAoSaude.self, from: dados) {
            envio = guardado
        }
    }

    // MARK: - A chave dos Ajustes

    func ajustar(_ ligado: Bool) {
        erro = nil
        if ligado {
            Task { await ligar() }
        } else {
            envio.desligar()
            guardar()
        }
    }

    /// Só fica ligado se a pessoa deixou gravar treinos na folha do iOS.
    private func ligar() async {
        guard arquivo != nil else { return }
        do {
            try await gravador.pedirPermissao()
        } catch {
            erro = Self.semResposta
            return
        }
        guard await permitiu() else {
            erro = gravador.recusado ? Self.semPermissao : Self.semResposta
            return
        }
        envio.ligar(em: Date())
        guardar()
    }

    /// O Saúde pode levar um instante para contar a resposta da folha.
    private func permitiu() async -> Bool {
        for _ in 0..<12 {
            if gravador.podeGravar { return true }
            try? await Task.sleep(for: .milliseconds(250))
        }
        return gravador.podeGravar
    }

    // MARK: - O envio

    func sincronizar(_ historico: Historico, pesoKg: Double?) {
        guard arquivo != nil, envio.ligado else { return }
        pedido = (historico, pesoKg)
        guard !enviando else { return }
        enviando = true
        Task {
            while let atual = pedido {
                pedido = nil
                await enviar(atual.historico, pesoKg: atual.pesoKg)
            }
            enviando = false
        }
    }

    private func enviar(_ historico: Historico, pesoKg: Double?) async {
        let pendentes = envio.pendentes(historico)
        guard !pendentes.isEmpty else { return }
        guard gravador.podeGravar else {
            erro = Self.semPermissao
            return
        }
        do {
            for visita in pendentes {
                try await gravador.gravar(visita, pesoKg: pesoKg)
                envio.marcarEnviada(visita)
                guardar()
            }
            erro = nil
        } catch {
            erro = "O último treino ainda não foi para o Saúde. O app tenta de novo quando você voltar. (\(error.localizedDescription))"
        }
    }

    private static let semResposta = "O Saúde demorou a responder. Toque na opção de novo."
    private static let semPermissao = "O Saúde não deixou gravar. Abra o app Saúde, toque na sua foto, "
        + "depois em Apps e em LibertyX Treino, e permita gravar os treinos."

    private func guardar() {
        guard let arquivo else { return }
        do {
            try JSONEncoder().encode(envio).write(to: arquivo, options: .atomic)
        } catch {
            print("SaudeStore: não deu para salvar (\(error.localizedDescription))")
        }
    }
}
