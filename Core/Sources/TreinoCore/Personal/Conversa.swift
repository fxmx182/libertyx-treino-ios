import Foundation

/// Uma conversa com o Personal: as mensagens em ordem, da mais antiga para a
/// mais nova. O título nasce da 1ª mensagem da pessoa.
public struct Conversa: Codable, Identifiable, Equatable {
    /// Título automático: no máximo 40 caracteres, o "…" conta nesse limite.
    public static let tituloMaximo = 40
    /// Título de uma conversa que ainda não tem mensagem da pessoa.
    public static let tituloPadrao = "Nova conversa"

    public var id: UUID
    public var titulo: String
    public var criadaEm: Date
    public var atualizadaEm: Date
    public var mensagens: [MensagemDoChat]

    public init(id: UUID = UUID(),
                titulo: String = Conversa.tituloPadrao,
                criadaEm: Date = Date(),
                atualizadaEm: Date = Date(),
                mensagens: [MensagemDoChat] = []) {
        self.id = id
        self.titulo = titulo
        self.criadaEm = criadaEm
        self.atualizadaEm = atualizadaEm
        self.mensagens = mensagens
    }

    /// Acrescenta uma mensagem no fim e mexe em `atualizadaEm`. A 1ª mensagem
    /// da pessoa vira o título (quando o título ainda é o padrão).
    public mutating func acrescentar(_ mensagem: MensagemDoChat) {
        mensagens.append(mensagem)
        atualizadaEm = mensagem.data
        if titulo == Conversa.tituloPadrao, mensagem.papel == .usuario, let texto = mensagem.textoLimpo {
            titulo = Conversa.tituloAutomatico(texto)
        }
    }

    /// A última mensagem (nil na conversa vazia).
    public var ultimaMensagem: MensagemDoChat? { mensagens.last }

    /// Prévia para a lista: o texto da última mensagem em texto simples
    /// (markdown limpo, numa linha só — `TextoSimples.deMarkdown`).
    public var previa: String? {
        ultimaMensagem?.textoLimpo.map(TextoSimples.deMarkdown)
    }

    /// Título da conversa a partir de uma mensagem da pessoa: no máximo 40
    /// caracteres, sem quebrar palavra, com "…" quando cortou.
    public static func tituloAutomatico(_ texto: String) -> String {
        let umaLinha = texto
            .components(separatedBy: .newlines)
            .first?
            .trimmingCharacters(in: .whitespaces) ?? ""
        let compacto = umaLinha.split(separator: " ").joined(separator: " ")
        if compacto.count <= tituloMaximo { return compacto }

        // Corta deixando espaço para o "…"; se a 1ª palavra não cabe, corta seco.
        let pedaco = String(compacto.prefix(tituloMaximo - 1))
            .trimmingCharacters(in: .whitespaces)
        guard let ultimoEspaco = pedaco.lastIndex(of: " ") else { return pedaco + "…" }
        let cortado = pedaco.dropLast(pedaco.distance(from: ultimoEspaco, to: pedaco.endIndex))
        return cortado.isEmpty ? pedaco + "…" : cortado + "…"
    }
}