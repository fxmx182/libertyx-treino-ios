import Foundation

/// A pasta do app onde ficam os JSON (`Application Support/<pasta>`).
///
/// Se a pasta de verdade não existir (aparece em algum lugar estranho), volta
/// para a pasta temporária: o app nunca trava por falta de disco.
enum PastasDoApp {
    static func criar(_ nome: String) -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        let pasta = base.appendingPathComponent(nome, isDirectory: true)
        try? FileManager.default.createDirectory(at: pasta, withIntermediateDirectories: true)
        return pasta
    }
}