import Foundation

/// Cinematica inversa de UM braco (ombro + cotovelo) para a mao chegar no alvo.
/// Solucao GEOMETRICA EXATA: uma passada de formulas, sem iteracao, sem busca.
/// So devolve posicoes (cotovelo, punho, mao) — o app e a previa so desenham
/// posicoes, nao precisam dos angulos das articulacoes.
///
/// S = ombro, T = alvo (onde a MAO fica), L1 = ombro->cotovelo, L2 = cotovelo->mao.
struct BracoIK {
    /// Ombro -> cotovelo (m).
    static let l1 = 0.29
    /// Cotovelo -> mao (m) = antebraço 0.26 + mao 0.09, punho reto.
    static let l2 = 0.35
    /// Abertura entre os dois elcos com o cotovelo no limite de flexao (160°).
    static let aberturaMinima = 20.0
    /// Distancia ombro->mao com o cotovelo a 160° de flexao.
    static let distanciaMinima =
        (l1 * l1 + l2 * l2 - 2 * l1 * l2 * cos(aberturaMinima * .pi / 180)).squareRoot()
    /// Distancia ombro->mao com o braco quase reto (nunca exato: h > 0).
    static let alcanceMaximo = l1 + l2 - 0.0001
    /// Fração do antebraço: onde o punho fica entre cotovelo e mao.
    static let fracaoPunho = 0.26 / 0.35

    let ombro: Vetor3   // S, no mundo JAancorado
    let alvo: Vetor3    // T, no mundo JAancorado (onde a mao fica)
    let polo: Vetor3    // para onde o cotovelo aponta, no mundo

    /// Resultado: posicoes de cotovelo, punho e mao no mundo.
    struct Resultado { var cotovelo: Vetor3; var punho: Vetor3; var mao: Vetor3 }

    func resolver() -> Resultado {
        let l1 = BracoIK.l1, l2 = BracoIK.l2
        let braco = alvo - ombro
        let distancia = braco.comprimento
        // d = |T - S| limitado a [distanciaMinima, alcanceMaximo].
        let d = min(max(distancia, BracoIK.distanciaMinima), BracoIK.alcanceMaximo)
        // u = direcao do braco; se S == T, usa a direcao do polo.
        let u = distancia > 1e-9 ? braco * (1 / distancia) : BracoIK.normalizar(polo)

        // Teorema dos cossenos: a = distancia ao longo de u ate o pe do
        // cotovelo, h = distancia perpendicular (altura do triangulo).
        let a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
        let h = max(0.0, l1 * l1 - a * a).squareRoot()
        // p = polo sem a componente em u, normalizado (plano do braco).
        let p = BracoIK.normalizar(polo - u * (polo.x * u.x + polo.y * u.y + polo.z * u.z))
        let lado = p.comprimento > 1e-9 ? p : BracoIK.perpendicularA(u)

        let cotovelo = ombro + u * a + lado * h
        let mao = ombro + u * d
        let punho = cotovelo + (mao - cotovelo) * BracoIK.fracaoPunho
        return Resultado(cotovelo: cotovelo, punho: punho, mao: mao)
    }

    private static func normalizar(_ v: Vetor3) -> Vetor3 {
        let c = v.comprimento
        return c > 1e-9 ? Vetor3(v.x / c, v.y / c, v.z / c) : .zero
    }

    /// Eixo unitario perpendicular a u, para quando o polo e paralelo ao braco.
    private static func perpendicularA(_ u: Vetor3) -> Vetor3 {
        let referencia = abs(u.x) < 0.9 ? Vetor3(1, 0, 0) : Vetor3(0, 1, 0)
        return normalizar(BracoIK.cruz(u, referencia))
    }

    private static func cruz(_ a: Vetor3, _ b: Vetor3) -> Vetor3 {
        Vetor3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
    }
}