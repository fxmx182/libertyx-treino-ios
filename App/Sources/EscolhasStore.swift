import Foundation
import Observation
import TreinoCore

/// As listas da pessoa e os exercícios ocultos (`EscolhasDoUsuario` do Core) em
/// JSON, na mesma pasta do histórico. Toda mudança passa por `mudar`, que grava.
@Observable
final class EscolhasStore {
    private(set) var escolhas: EscolhasDoUsuario
    /// `nil` no store de demonstração (que nunca toca o disco).
    private let arquivo: URL?

    init(pasta: URL? = nil) {
        let destino = pasta ?? PastasDoApp.criar("LibertyXTreino")
        let arquivo = destino.appendingPathComponent("escolhas.json")
        self.arquivo = arquivo
        escolhas = Self.ler(arquivo)
    }

    /// O store de mentirinha do modo captura: em memória, sem ler nem gravar.
    init(demonstracao escolhas: EscolhasDoUsuario) {
        arquivo = nil
        self.escolhas = escolhas
    }

    func mudar(_ mudanca: (inout EscolhasDoUsuario) -> Void) {
        mudanca(&escolhas)
        guardar()
    }

    /// Cria a lista, já com o exercício dentro se vier um; devolve o id.
    @discardableResult
    func criarLista(nome: String, com exercicio: String? = nil) -> UUID {
        let id = escolhas.criarLista(nome: nome).id
        if let exercicio { escolhas.alternar(exercicio, naLista: id) }
        guardar()
        return id
    }

    /// Arquivo estragado vira `escolhas-ruim.json`: a próxima gravação não o apaga.
    private static func ler(_ arquivo: URL) -> EscolhasDoUsuario {
        guard let dados = try? Data(contentsOf: arquivo) else { return EscolhasDoUsuario() }
        do {
            return try JSONDecoder().decode(EscolhasDoUsuario.self, from: dados)
        } catch {
            let copia = arquivo.deletingLastPathComponent().appendingPathComponent("escolhas-ruim.json")
            try? dados.write(to: copia, options: .atomic)
            return EscolhasDoUsuario()
        }
    }

    private func guardar() {
        guard let arquivo else { return }
        do {
            try JSONEncoder().encode(escolhas).write(to: arquivo, options: .atomic)
        } catch {
            print("EscolhasStore: não deu para salvar (\(error.localizedDescription))")
        }
    }
}
