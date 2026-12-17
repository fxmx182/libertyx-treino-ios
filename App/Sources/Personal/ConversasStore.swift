import Foundation
import Observation
import TreinoCore

/// Guarda o `ArquivoDeConversas` do Core em `Application Support/<pasta>`
/// (`conversas.json`), do mesmo jeito do `HistoricoStore`.
///
/// Ler um arquivo ruim não trava o app: ele começa vazio e o problemático é
/// guardado como `conversas.json.bak`. O streaming mexe no texto sem salvar a
/// cada pedaço: quem termina a resposta chama `salvar()`.
@Observable
final class ConversasStore {
    private(set) var arquivo: ArquivoDeConversas
    /// Último problema de leitura ou gravação (nil quando está tudo certo).
    private(set) var erro: String?
    /// `nil` no store de demonstração (que nunca toca o disco).
    private let disco: URL?
    /// Modo captura: nada é lido nem gravado em disco.
    private let emMemoria: Bool

    init(pasta: URL? = nil) {
        let destino = pasta ?? PastasDoApp.criar("LibertyXTreino")
        disco = destino.appendingPathComponent("conversas.json")
        emMemoria = false
        arquivo = ArquivoDeConversas()
        carregar()
    }

    /// O store de mentirinha do modo captura: as conversas vêm prontas e nada
    /// vai para o disco (nem o streaming grava).
    init(demonstracao arquivo: ArquivoDeConversas) {
        disco = nil
        emMemoria = true
        self.arquivo = arquivo
    }

    // MARK: - Leitura

    func carregar() {
        guard !emMemoria, let disco else { return }
        guard FileManager.default.fileExists(atPath: disco.path) else {
            arquivo = ArquivoDeConversas()
            return
        }
        do {
            arquivo = try ArquivoDeConversas.decodificar(Data(contentsOf: disco))
            erro = nil
        } catch {
            guardarComoBackup()
            arquivo = ArquivoDeConversas()
            erro = "Não deu para ler as conversas: \(error.localizedDescription)"
        }
    }

    /// Move o arquivo ilegível para `conversas.json.bak` (trocando um .bak antigo).
    private func guardarComoBackup() {
        guard let disco else { return }
        let backup = disco.appendingPathExtension("bak")
        try? FileManager.default.removeItem(at: backup)
        do {
            try FileManager.default.moveItem(at: disco, to: backup)
        } catch {
            print("ConversasStore: não deu para guardar o .bak (\(error.localizedDescription))")
        }
    }

    // MARK: - O que as telas usam

    var estaVazio: Bool { arquivo.conversas.isEmpty }

    /// A conversa aberta no chat (nil quando ela foi apagada).
    func conversa(_ id: UUID) -> Conversa? { arquivo.conversa(id) }

    /// Conversa nova no topo; o chat abre nela.
    @discardableResult
    func novaConversa(em: Date = Date()) -> Conversa {
        let criada = arquivo.nova(em: em)
        salvar()
        return criada
    }

    func apagar(_ id: UUID) {
        arquivo.apagar(id: id)
        salvar()
    }

    /// A mensagem da pessoa, na conversa `id`, e o arquivo salvo na hora.
    @discardableResult
    func acrescentarUsuario(_ texto: String, na id: UUID, em: Date = Date()) -> Bool {
        let vale = arquivo.acrescentar(MensagemDoChat(papel: .usuario, texto: texto, data: em),
                                       na: id, em: em)
        if vale { salvar() }
        return vale
    }

    /// Um pedaço da resposta do Personal (streaming): mexe no texto, não salva.
    func escreverResposta(_ texto: String, na id: UUID, em: Date = Date()) {
        arquivo.atualizarUltimaDoPersonal(texto: texto, na: id, em: em)
    }

    // MARK: - Gravação

    func salvar() {
        guard !emMemoria, let disco else { return }
        do {
            try arquivo.codificar().write(to: disco, options: .atomic)
            erro = nil
        } catch {
            erro = "Não deu para salvar as conversas: \(error.localizedDescription)"
        }
    }
}