import Foundation

/// Quem falou no chat: a pessoa ou o Personal.
///
/// Os valores crus são os que o servidor espera no corpo do pedido
/// (`"usuario"` e `"personal"`, sem acento).
public enum PapelDoChat: String, Codable, CaseIterable, Equatable {
    case usuario
    case personal
}

/// Uma mensagem do chat com o Personal.
public struct MensagemDoChat: Codable, Identifiable, Equatable {
    public var id: UUID
    public var papel: PapelDoChat
    public var texto: String
    public var data: Date

    public init(id: UUID = UUID(), papel: PapelDoChat, texto: String, data: Date = Date()) {
        self.id = id
        self.papel = papel
        self.texto = texto
        self.data = data
    }

    /// O texto sem espaço nas pontas; `nil` quando só tinha espaço (o servidor
    /// recusa mensagem vazia, então o pedido não manda essas).
    public var textoLimpo: String? {
        let limpo = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        return limpo.isEmpty ? nil : limpo
    }
}