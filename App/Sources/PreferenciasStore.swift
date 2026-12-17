import Foundation
import Observation
import TreinoCore

/// Os ajustes do treino (`PreferenciasDeTreino` do Core) em JSON, na mesma
/// pasta do histórico. A partir da tarefa 011a o app salva tudo em JSON.
@Observable
final class PreferenciasStore {
    private(set) var preferencias: PreferenciasDeTreino
    /// `nil` no store de demonstração (que nunca toca o disco).
    private let arquivo: URL?
    /// Modo captura: nada é lido nem gravado em disco.
    private let emMemoria: Bool

    init(pasta: URL? = nil) {
        let destino = pasta ?? PastasDoApp.criar("LibertyXTreino")
        arquivo = destino.appendingPathComponent("preferencias.json")
        emMemoria = false
        preferencias = PreferenciasDeTreino()
        carregar()
    }

    /// O store de mentirinha do modo captura: em memória, sem ler nem gravar.
    init(demonstracao preferencias: PreferenciasDeTreino) {
        arquivo = nil
        emMemoria = true
        self.preferencias = preferencias
    }

    func carregar() {
        guard !emMemoria, let arquivo else { return }
        guard FileManager.default.fileExists(atPath: arquivo.path) else { return }
        do {
            let dados = try Data(contentsOf: arquivo)
            preferencias = try JSONDecoder().decode(PreferenciasDeTreino.self, from: dados)
        } catch {
            preferencias = PreferenciasDeTreino()
        }
    }

    func guardar() {
        guard !emMemoria, let arquivo else { return }
        do {
            let codificador = JSONEncoder()
            try codificador.encode(preferencias).write(to: arquivo, options: .atomic)
        } catch {
            print("PreferenciasStore: não deu para salvar (\(error.localizedDescription))")
        }
    }

    // MARK: - O que a tela de Ajustes mexe

    func ajustarDescanso(para segundos: TimeInterval) {
        preferencias.descansoPadrao = PreferenciasDeTreino.limitarDescanso(segundos)
        guardar()
    }

    /// `nil` = "Do exercício" (usa o `seriesPadrao` do próprio exercício).
    func ajustarSeries(_ numero: Int?) {
        preferencias.seriesPadrao = numero
        guardar()
    }

    func ajustarSom(_ ligado: Bool) {
        preferencias.som = ligado
        guardar()
    }

    func ajustarVibracao(_ ligado: Bool) {
        preferencias.vibracao = ligado
        guardar()
    }
}