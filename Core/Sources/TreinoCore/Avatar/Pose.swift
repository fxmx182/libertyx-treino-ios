import Foundation

/// Uma pose completa do avatar: posicao/rotacao da raiz (quadril) e os
/// angulos de cada ponto giratorio. Ponto ausente do diccionario = angulos zero.
/// A chave .quadril em `angulos` e ignorada (use `raizRotacao`).
public struct Pose: Equatable {
    public var raizPosicao: Vetor3
    public var raizRotacao: Angulos
    public var angulos: [Ponto: Angulos]

    public init(
        raizPosicao: Vetor3 = Vetor3(0, 0.95, 0),
        raizRotacao: Angulos = .zero,
        angulos: [Ponto: Angulos] = [:]
    ) {
        self.raizPosicao = raizPosicao
        self.raizRotacao = raizRotacao
        self.angulos = angulos
    }

    /// Postura de repouso: em pe, bracos caidos ao lado do corpo, olhando para +Z.
    public static let repouso = Pose()

    /// Angulos do ponto, ignorando a chave .quadril (que usa raizRotacao).
    func angulosDe(_ ponto: Ponto) -> Angulos {
        if ponto == .quadril { return raizRotacao }
        return angulos[ponto] ?? .zero
    }
}