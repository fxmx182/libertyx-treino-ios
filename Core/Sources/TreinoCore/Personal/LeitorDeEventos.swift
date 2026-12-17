import Foundation

/// O que o leitor devolve para cada linha do stream do servidor.
public enum EventoDoPersonal: Equatable {
    case texto(String)
    case fim
    case erro(String)
}

/// Lê as linhas do stream (`text/event-stream`) do servidor, uma por vez, e
/// devolve o evento de cada linha que vale.
///
/// O servidor manda `data: {"texto":"…"}` pedaço a pedaço, `data: {"fim":true}`
/// no fim e `data: {"erro":"…"}` quando a IA cai no meio do stream. Linha vazia,
/// comentário (":"…) e cabeçalhe (`event:`, `id:`) são ignorados; depois do fim
/// ou do erro nada mais é aceito.
public struct LeitorDeEventos {
    /// O `data:` de cada evento (o corpo é JSON).
    private static let prefixo = "data:"
    /// O JSON de um evento do stream.
    private struct EventoNoStream: Decodable {
        var texto: String?
        var fim: Bool?
        var erro: String?
    }

    /// Depois de `.fim` ou `.erro` o stream acabou: linhas restantes são ignoradas.
    private var terminou = false

    /// Um leitor novo: nenhum evento lido ainda.
    public init() {}

    /// Processa uma linha; `nil` quando ela não é um evento.
    public mutating func processar(_ linha: String) -> EventoDoPersonal? {
        guard !terminou else { return nil }
        let pedaco = linha.trimmingCharacters(in: .whitespaces)
        guard pedaco.hasPrefix(Self.prefixo) else { return nil }

        let dados = pedaco.dropFirst(Self.prefixo.count).trimmingCharacters(in: .whitespaces)
        // JSON que não é o formato do servidor (ou veio quebrado) é ignorado.
        guard !dados.isEmpty,
              let evento = try? decoder.decode(EventoNoStream.self, from: Data(dados.utf8)) else {
            return nil
        }

        if let erro = evento.erro, !erro.isEmpty {
            terminou = true
            return .erro(erro)
        }
        if evento.fim == true {
            terminou = true
            return .fim
        }
        guard let texto = evento.texto, !texto.isEmpty else { return nil }
        return .texto(texto)
    }

    private let decoder = JSONDecoder()
}