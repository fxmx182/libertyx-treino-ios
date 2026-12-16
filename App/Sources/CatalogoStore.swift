import Foundation
import Observation
import TreinoCore

/// Carrega o catálogo de exercícios UMA vez, da pasta `exercicios` do bundle.
/// Se falhar, guarda a mensagem de erro para a tela mostrar.
@Observable
final class CatalogoStore {
    private(set) var catalogo: Catalogo?
    private(set) var erro: String?
    private var jaCarregou = false

    func carregarSePrecisar() {
        guard !jaCarregou else { return }
        jaCarregou = true
        do {
            catalogo = try Catalogo.carregar(pasta: pastaDoBundle())
        } catch {
            erro = error.localizedDescription
        }
    }

    /// A pasta de referência `exercicios/` vem direto no bundle do app.
    private func pastaDoBundle() throws -> URL {
        let pasta = Bundle.main.bundleURL.appendingPathComponent("exercicios", isDirectory: true)
        guard FileManager.default.fileExists(atPath: pasta.path) else {
            throw NSError(domain: "TreinoApp.CatalogoStore", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "A pasta de exercícios não veio no app.",
            ])
        }
        return pasta
    }
}