import Foundation
import Observation
import TreinoCore

/// Guarda o `Historico` do Core em `Application Support/LibertyXTreino/historico.json`.
///
/// Ler um arquivo ruim não trava o app: ele começa vazio e o arquivo problemático
/// é guardado como `historico.json.bak`.
@Observable
final class HistoricoStore {
    private(set) var historico: Historico
    /// Último problema de leitura ou gravação (nil quando está tudo certo).
    private(set) var erro: String?
    /// `nil` no store de demonstração (que nunca toca o disco).
    private let arquivo: URL?
    /// Modo captura: nada é lido nem gravado em disco.
    private let emMemoria: Bool

    init(pasta: URL? = nil) {
        let destino = pasta ?? PastasDoApp.criar("LibertyXTreino")
        arquivo = destino.appendingPathComponent("historico.json")
        emMemoria = false
        historico = Historico()
        carregar()
    }

    /// O store de mentirinha do modo captura: os registros vêm prontos e nada
    /// vai para o disco (`emMemoria` desliga leitura e gravação).
    init(demonstracao historico: Historico) {
        arquivo = nil
        emMemoria = true
        self.historico = historico
    }

    // MARK: - Leitura

    func carregar() {
        guard !emMemoria, let arquivo else { return }
        guard FileManager.default.fileExists(atPath: arquivo.path) else {
            historico = Historico()
            return
        }
        do {
            historico = try Historico.decodificar(Data(contentsOf: arquivo))
            erro = nil
        } catch {
            guardarComoBackup()
            historico = Historico()
            erro = "Não deu para ler o histórico: \(error.localizedDescription)"
        }
    }

    /// Move o arquivo ilegível para `historico.json.bak` (trocando um .bak antigo).
    private func guardarComoBackup() {
        guard let arquivo else { return }
        let backup = arquivo.appendingPathExtension("bak")
        try? FileManager.default.removeItem(at: backup)
        do {
            try FileManager.default.moveItem(at: arquivo, to: backup)
        } catch {
            print("HistoricoStore: não deu para guardar o .bak (\(error.localizedDescription))")
        }
    }

    // MARK: - Gravação

    /// Guarda um registro novo e salva o arquivo inteiro.
    func adicionar(_ registro: RegistroDeExercicio) {
        historico.adicionar(registro)
        salvar()
    }

    func salvar() {
        guard !emMemoria, let arquivo else { return }
        do {
            try historico.codificar().write(to: arquivo, options: .atomic)
            erro = nil
        } catch {
            erro = "Não deu para salvar o histórico: \(error.localizedDescription)"
        }
    }

    // MARK: - O que as telas usam

    /// Registros de hoje, do mais novo para o mais antigo.
    func feitosHoje(em agora: Date = Date()) -> [RegistroDeExercicio] {
        return historico.feitosNoDia(agora)
    }

    /// Quantas séries foram feitas hoje.
    func seriesDeHoje(em agora: Date = Date()) -> Int {
        return feitosHoje(em: agora).reduce(0) { $0 + $1.series.count }
    }

    /// Quanto tempo (segundos) somado nos treinos de hoje.
    func tempoDeHoje(em agora: Date = Date()) -> TimeInterval {
        return feitosHoje(em: agora).reduce(0) { $0 + $1.duracao }
    }

    /// Seguidos de treino até hoje (0 se hoje e ontem estão vazios).
    func diasSeguidos(em agora: Date = Date()) -> Int {
        return historico.diasSeguidos(ate: agora)
    }

    /// Exercícios já feitos hoje (para o ✓ dourado da lista do grupo).
    func feitosHojeIDs(em agora: Date = Date()) -> Set<String> {
        return Set(feitosHoje(em: agora).map(\.exercicioID))
    }

    /// O último registro do exercício, para sugerir repetição e peso na série.
    func ultimoRegistro(de exercicioID: String) -> RegistroDeExercicio? {
        return historico.ultimoRegistro(de: exercicioID)
    }
}