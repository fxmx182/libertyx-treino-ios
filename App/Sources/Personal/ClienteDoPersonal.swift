import Foundation
import TreinoCore

/// Fala com o servidor da tarefa 013: `POST /api/personal/mensagem` em streaming
/// (`text/event-stream`), com as linhas indo direto para o `LeitorDeEventos`.
///
/// URL e chave vêm do Info.plist: `PersonalURL` e `PersonalChave` (o CI preenche
/// `$(PERSONAL_CHAVE)`; a chave nunca fica no código). O identificador do
/// aparelho é um UUID gerado uma vez e guardado em `UserDefaults`.
struct ClienteDoPersonal {
    /// Falha com uma mensagem em pt-BR pronta para o balão de erro do chat.
    struct Falha: Error {
        var mensagem: String
    }

    /// A rota do servidor (o `PersonalURL` é a base, sem barra no fim).
    private static let caminho = "api/personal/mensagem"
    /// Segundos esperando pedaço do stream antes de desistir.
    private static let esperaPedaco: TimeInterval = 120

    // MARK: - Do Info.plist e do aparelho

    /// `PersonalURL`; nil quando o Info.plist não traz ou não é uma URL.
    static var urlDoServidor: URL? {
        guard let texto = Bundle.main.object(forInfoDictionaryKey: "PersonalURL") as? String,
              !texto.trimmingCharacters(in: .whitespaces).isEmpty,
              let url = URL(string: texto.trimmingCharacters(in: .whitespaces)) else { return nil }
        return url
    }

    /// `PersonalChave` (vazia quando o build não recebeu a chave do CI).
    static var chaveDoApp: String {
        let bruto = (Bundle.main.object(forInfoDictionaryKey: "PersonalChave") as? String) ?? ""
        return bruto.trimmingCharacters(in: .whitespaces)
    }

    /// O UUID deste aparelho: gerado uma vez, guardado para sempre no aparelho.
    static var identificadorDoAparelho: String {
        let chave = "LibertyXTreino.Personal.Aparelho"
        if let guardado = UserDefaults.standard.string(forKey: chave), !guardado.isEmpty { return guardado }
        let novo = UUID().uuidString
        UserDefaults.standard.set(novo, forKey: chave)
        return novo
    }

    // MARK: - Enviar

    /// Manda o pedido e entrega cada pedaço da resposta; volta quando o stream
    /// termina. Cancelar a `Task` de quem chamou para a conexão (é o botão parar).
    func enviar(pedido: PedidoAoPersonal, aoPedaco: @escaping (String) -> Void) async throws {
        guard let url = Self.urlDoServidor else {
            throw Falha(mensagem: "O app não sabe onde fica o servidor. Avise quem indicou o app.")
        }
        let (bytes, resposta) = try await bytesDo(requisicao(pedido: pedido, na: url))
        let status = (resposta as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw Falha(mensagem: try await Self.mensagemDoErro(bytes: bytes, status: status))
        }

        var leitor = LeitorDeEventos()
        for try await linha in bytes.lines {
            guard let evento = leitor.processar(linha) else { continue }
            switch evento {
            // O pedaço volta para o MainActor: quem chama mexe no estado da tela.
            case let .texto(texto): await MainActor.run { aoPedaco(texto) }
            case let .erro(mensagem): throw Falha(mensagem: mensagem)
            case .fim: return
            }
        }
    }

    private func requisicao(pedido: PedidoAoPersonal, na url: URL) throws -> URLRequest {
        var requisicao = URLRequest(url: url.appendingPathComponent(Self.caminho))
        requisicao.httpMethod = "POST"
        requisicao.timeoutInterval = Self.esperaPedaco
        requisicao.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requisicao.setValue(Self.chaveDoApp, forHTTPHeaderField: "X-Chave-App")
        requisicao.setValue(Self.identificadorDoAparelho, forHTTPHeaderField: "X-Aparelho")
        requisicao.httpBody = try pedido.codificar()
        return requisicao
    }

    /// Abre a conexão; erro de rede vira uma Falha em pt-BR.
    private func bytesDo(_ requisicao: URLRequest) async throws -> (URLSession.AsyncBytes, URLResponse) {
        do {
            return try await URLSession.shared.bytes(for: requisicao)
        } catch let erro as URLError {
            switch erro.code {
            case .notConnectedToInternet, .networkConnectionLost:
                throw Falha(mensagem: "Sem internet. Confira a conexão e tente de novo.")
            case .cancelled:
                throw CancellationError()   // o botão parar
            default:
                throw Falha(mensagem: "Não deu para falar com o servidor. Tente de novo.")
            }
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw Falha(mensagem: "Não deu para falar com o servidor. Tente de novo.")
        }
    }

    // MARK: - Erro antes do stream

    /// O erro que vem em JSON (`{"erro":"…"}`) ou a mensagem do status.
    /// Lê o stream inteiro (`throws`: o stream pode falhar no meio).
    private static func mensagemDoErro(bytes: URLSession.AsyncBytes, status: Int) async throws -> String {
        var brutos: [UInt8] = []
        for try await byte in bytes { brutos.append(byte) }
        let texto = String(decoding: brutos, as: UTF8.self)
        if let dados = texto.data(using: .utf8),
           let erro = try? JSONDecoder().decode(ErroNoJSON.self, from: dados),
           let mensagem = erro.erro, !mensagem.isEmpty {
            return mensagem
        }
        switch status {
        case 401: return "A chave do app não é aceita. Avise quem indicou o app."
        case 429: return "Mensagens demais agora. Espere um minuto e tente de novo."
        case 503: return "O Personal está ocupado. Tente de novo em instantes."
        default: return "Não deu para responder (código \(status)). Tente de novo."
        }
    }

    /// O `{"erro":"…"}` do servidor.
    private struct ErroNoJSON: Decodable {
        var erro: String?
    }
}