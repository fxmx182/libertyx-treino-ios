import Foundation

/// O arquivo das conversas do Personal (`conversas.json`): do mais recente para
/// o mais antigo.
public struct ArquivoDeConversas: Codable, Equatable {
    public var conversas: [Conversa]

    public init(conversas: [Conversa] = []) {
        self.conversas = conversas
    }

    // MARK: - Conversas

    /// Cria uma conversa vazia no topo e a devolve (o chat abre com ela).
    @discardableResult
    public mutating func nova(em: Date = Date()) -> Conversa {
        let conversa = Conversa(criadaEm: em, atualizadaEm: em)
        conversas.insert(conversa, at: 0)
        return conversa
    }

    public func conversa(_ id: UUID) -> Conversa? {
        conversas.first { $0.id == id }
    }

    public mutating func apagar(id: UUID) {
        conversas.removeAll { $0.id == id }
    }

    /// Acrescenta à conversa mais recente (a que está aberta no chat); se o
    /// arquivo está vazio, cria uma.
    public mutating func acrescentar(_ mensagem: MensagemDoChat, em: Date = Date()) {
        if conversas.isEmpty { nova(em: em) }
        acrescentar(mensagem, na: conversas[0].id, em: em)
    }

    /// Acrescenta à conversa de `id`; `false` quando não existe.
    @discardableResult
    public mutating func acrescentar(_ mensagem: MensagemDoChat, na id: UUID, em: Date = Date()) -> Bool {
        guard let indice = conversas.firstIndex(where: { $0.id == id }) else { return false }
        conversas[indice].acrescentar(mensagem)
        reordenar()
        return true
    }

    // MARK: - Streaming

    /// Escreve o texto na última mensagem do Personal da conversa mais recente.
    public mutating func atualizarUltimaDoPersonal(texto: String, em: Date = Date()) {
        guard !conversas.isEmpty else { return }
        atualizarUltimaDoPersonal(texto: texto, na: conversas[0].id, em: em)
    }

    /// O mesmo na conversa de `id` (o chat guarda qual conversa está aberta).
    /// Se a última mensagem não é do Personal, acrescenta uma do Personal.
    public mutating func atualizarUltimaDoPersonal(texto: String, na id: UUID, em: Date = Date()) {
        guard let indice = conversas.firstIndex(where: { $0.id == id }) else { return }
        let ultimo = conversas[indice].mensagens.indices.last
        if let ultimo, conversas[indice].mensagens[ultimo].papel == .personal {
            conversas[indice].mensagens[ultimo].texto = texto
        } else {
            conversas[indice].acrescentar(MensagemDoChat(papel: .personal, texto: texto, data: em))
        }
        conversas[indice].atualizadaEm = em
        reordenar()
    }

    // MARK: - Arquivo

    public func codificar() throws -> Data {
        let codificador = JSONEncoder()
        codificador.dateEncodingStrategy = .iso8601
        return try codificador.encode(self)
    }

    public static func decodificar(_ dados: Data) throws -> ArquivoDeConversas {
        let decodificador = JSONDecoder()
        decodificador.dateDecodingStrategy = .iso8601
        return try decodificador.decode(ArquivoDeConversas.self, from: dados)
    }

    /// Mais recente primeiro.
    private mutating func reordenar() {
        conversas.sort { $0.atualizadaEm > $1.atualizadaEm }
    }
}