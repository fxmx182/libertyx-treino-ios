import Foundation

/// Texto simples para prévia e rótulos: o markdown da resposta do Personal vira
/// uma linha só de texto limpo (sem `**`, `#` nem marcadores de lista).
public enum TextoSimples {
    /// O separador entre as linhas que sobram: " · ".
    public static let separador = " · "

    /// Limpa o markdown e junta as linhas com " · ":
    /// - `**negrito**` e `__negrito__` perdem os marcadores;
    /// - `#` de início de linha sai (títulos viram texto);
    /// - `- `, `* ` e `+ ` de início de linha saem (marcadores de lista);
    /// - linhas vazias somem.
    public static func deMarkdown(_ texto: String) -> String {
        let partes = texto
            .components(separatedBy: .newlines)
            .map(limpaLinha)
            .filter { !$0.isEmpty }
        return partes.joined(separator: separador)
    }

    private static func limpaLinha(_ linha: String) -> String {
        var limpa = linha.trimmingCharacters(in: .whitespaces)
        // Título: "# Título", "## Título"… (o `#` e os espaços vão embora).
        while limpa.hasPrefix("#") {
            limpa = String(limpa.dropFirst()).trimmingCharacters(in: .whitespaces)
        }
        // Marcador de lista: "- item", "* item", "+ item".
        for marcador in ["- ", "* ", "+ "] where limpa.hasPrefix(marcador) {
            limpa = String(limpa.dropFirst(marcador.count))
                .trimmingCharacters(in: .whitespaces)
        }
        // Negrito (e o itálico com `__`).
        limpa = limpa.replacingOccurrences(of: "**", with: "")
            .replacingOccurrences(of: "__", with: "")
        return limpa.trimmingCharacters(in: .whitespaces)
    }
}