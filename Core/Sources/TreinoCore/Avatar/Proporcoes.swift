import Foundation

/// Medidas de um corpo: um deslocamento por ponto (do pai para o filho).
/// Sem uma entrada, vale a medida de hoje (`Ponto.deslocamento`). Vem do
/// Blender (`ferramentas/avatar/medir_proporcoes.py`), em coordenadas do Core.
public struct Proporcoes: Codable, Equatable {
    /// As medidas de hoje: nenhum deslocamento sobrescrito.
    public static let padrao = Proporcoes()

    public var corpo: String?                 // "mulher"/"homem"; nil = padrao
    public var deslocamentos: [Ponto: Vetor3]

    public init(corpo: String? = nil, deslocamentos: [Ponto: Vetor3] = [:]) {
        self.corpo = corpo
        self.deslocamentos = deslocamentos
    }

    /// Deslocamento do ponto: o do corpo, senao o de hoje.
    public func deslocamento(_ ponto: Ponto) -> Vetor3 {
        deslocamentos[ponto] ?? ponto.deslocamento
    }

    /// Le um `proporcoes-<corpo>.json`. Ponto desconhecido no arquivo falha.
    public static func carregar(url: URL) throws -> Proporcoes {
        let arquivo = try JSONDecoder().decode(Formato.self, from: Data(contentsOf: url))
        var deslocamentos: [Ponto: Vetor3] = [:]
        for (nome, vetor) in arquivo.deslocamentos {
            guard let ponto = Ponto(rawValue: nome) else {
                throw DecodingError.dataCorrupted(DecodingError.Context(
                    codingPath: [], debugDescription: "ponto desconhecido no JSON: \"\(nome)\""))
            }
            deslocamentos[ponto] = vetor
        }
        return Proporcoes(corpo: arquivo.corpo, deslocamentos: deslocamentos)
    }

    /// O JSON tem as chaves como texto: {"corpo": ..., "deslocamentos": {...}}.
    private struct Formato: Codable {
        var corpo: String?
        var deslocamentos: [String: Vetor3]
    }
}