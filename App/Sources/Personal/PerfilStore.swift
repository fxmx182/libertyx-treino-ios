import Foundation
import Observation
import TreinoCore

/// Guarda o `PerfilDoAluno` do Core em `Application Support/<pasta>/perfil.json`.
///
/// Tudo é opcional: sem nada preenchido o Personal pergunta antes de responder.
@Observable
final class PerfilStore {
    private(set) var perfil: PerfilDoAluno
    /// Último problema de leitura ou gravação (nil quando está tudo certo).
    private(set) var erro: String?
    /// `nil` no store de demonstração (que nunca toca o disco).
    private let disco: URL?
    /// Modo captura: nada é lido nem gravado em disco.
    private let emMemoria: Bool

    init(pasta: URL? = nil) {
        let destino = pasta ?? PastasDoApp.criar("LibertyXTreino")
        disco = destino.appendingPathComponent("perfil.json")
        emMemoria = false
        perfil = PerfilDoAluno()
        carregar()
    }

    /// O store de mentirinha do modo captura: o perfil vem pronto e nada vai
    /// para o disco (nem o "Apagar perfil" grava).
    init(demonstracao perfil: PerfilDoAluno) {
        disco = nil
        emMemoria = true
        self.perfil = perfil
    }

    // MARK: - Leitura

    func carregar() {
        guard !emMemoria, let disco else { return }
        guard FileManager.default.fileExists(atPath: disco.path) else {
            perfil = PerfilDoAluno()
            return
        }
        do {
            perfil = try PerfilDoAluno.decodificar(Data(contentsOf: disco))
            erro = nil
        } catch {
            guardarComoBackup()
            perfil = PerfilDoAluno()
            erro = "Não deu para ler o perfil: \(error.localizedDescription)"
        }
    }

    /// Move o arquivo ilegível para `perfil.json.bak` (trocando um .bak antigo).
    private func guardarComoBackup() {
        guard let disco else { return }
        let backup = disco.appendingPathExtension("bak")
        try? FileManager.default.removeItem(at: backup)
        do {
            try FileManager.default.moveItem(at: disco, to: backup)
        } catch {
            print("PerfilStore: não deu para guardar o .bak (\(error.localizedDescription))")
        }
    }

    // MARK: - O que as telas usam

    /// Mexe em uma parte do perfil: o formulário escreve campo por campo sem
    /// expor o setter de `perfil`. Gravar no disco continua sendo `salvar()`.
    func mudando(_ muda: (inout PerfilDoAluno) -> Void) {
        muda(&perfil)
    }

    /// Tem alguma coisa escrita (o app oferece o perfil quando ainda não tem).
    var estaPreenchido: Bool {
        let p = perfil
        return p.nome != nil || p.idade != nil || p.sexo != nil || p.pesoKg != nil
            || p.alturaCm != nil || p.objetivo != nil || p.nivel != nil || p.diasPorSemana != nil
            || p.restricoes != nil || p.alimentacao != nil
    }

    /// Apaga tudo (o "Apagar perfil" do formulário).
    func apagar() {
        perfil = PerfilDoAluno()
        salvar()
    }

    // MARK: - Gravação

    func salvar() {
        guard !emMemoria, let disco else { return }
        do {
            try perfil.codificar().write(to: disco, options: .atomic)
            erro = nil
        } catch {
            erro = "Não deu para salvar o perfil: \(error.localizedDescription)"
        }
    }
}