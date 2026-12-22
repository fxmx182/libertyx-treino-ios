import Foundation

public extension Exercicio {
    /// O vídeo de como se faz. Sem `video` no JSON, cai na busca do YouTube.
    var linkDoVideo: URL {
        guard let video, Exercicio.idDeVideoValido(video) else { return linkDeMaisVideos }
        return URL(string: "https://www.youtube.com/watch?v=\(video)") ?? linkDeMaisVideos
    }

    /// A busca do YouTube pelo nome do exercício (outros vídeos, ou se o
    /// escolhido sair do ar).
    var linkDeMaisVideos: URL {
        var partes = URLComponents()
        partes.scheme = "https"
        partes.host = "www.youtube.com"
        partes.path = "/results"
        partes.queryItems = [URLQueryItem(name: "search_query", value: "\(nome) execução correta")]
        return partes.url ?? URL(string: "https://www.youtube.com")!
    }

    /// Id do YouTube: 11 caracteres de A–Z, a–z, 0–9, "-" e "_".
    static func idDeVideoValido(_ id: String) -> Bool {
        return id.range(of: "^[A-Za-z0-9_-]{11}$", options: .regularExpression) != nil
    }
}
