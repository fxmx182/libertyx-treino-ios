import Foundation

/// Cinematica inversa de UM braco (ombro + cotovelo) para a mao chegar no alvo.
/// Solucao GEOMETRICA EXATA: uma passada de formulas, sem iteracao, sem busca.
/// So devolve posicoes (cotovelo, punho, mao) — o app e a previa so desenham
/// posicoes, nao precisam dos angulos das articulacoes.
///
/// S = ombro, T = alvo (onde a MAO fica), L1 = ombro->cotovelo, L2 = cotovelo->mao.
struct BracoIK {
    /// Os comprimentos de hoje (o braco do Core antigo).
    static let l1 = ComprimentosBraco.padrao.l1
    static let l2 = ComprimentosBraco.padrao.l2
    static let aberturaMinima = ComprimentosBraco.aberturaMinima
    static let distanciaMinima = ComprimentosBraco.padrao.distanciaMinima
    static let alcanceMaximo = ComprimentosBraco.padrao.alcanceMaximo
    static let fracaoPunho = ComprimentosBraco.padrao.fracaoPunho

    let ombro: Vetor3   // S, no mundo JAancorado
    let alvo: Vetor3    // T, no mundo JAancorado (onde a mao fica)
    let polo: Vetor3    // para onde o cotovelo aponta, no mundo
    /// Comprimentos do corpo em uso (sem isso, os de hoje).
    var comprimentos: ComprimentosBraco = .padrao

    /// Resultado: posicoes de cotovelo, punho e mao no mundo.
    struct Resultado { var cotovelo: Vetor3; var punho: Vetor3; var mao: Vetor3 }

    func resolver() -> Resultado {
        let r = IkDoisEtcossos.resolver(cabeca: ombro, alvo: alvo, polo: polo,
                                        l1: comprimentos.l1, l2: comprimentos.l2,
                                        minimo: comprimentos.distanciaMinima,
                                        maximo: comprimentos.alcanceMaximo)
        return Resultado(cotovelo: r.junta,
                         punho: r.junta + (r.ponta - r.junta) * comprimentos.fracaoPunho,
                         mao: r.ponta)
    }
}

/// A mesma matematica do IK, generalizada para DOIS elcos (braco e perna):
/// `IkDoisEtcossos.resolver` devolve a junta e a ponta; os elcos l1 e l2 e os
/// limites (minimo = flexao maxima, maximo = braco quase reto) vem de fora.
/// Usado pelo `BracoIK` (a mao) e pela perna (tarefa 007e2, pe no chao).
enum IkDoisEtcossos {
    struct Resultado { var junta: Vetor3; var ponta: Vetor3 }

    static func resolver(cabeca: Vetor3, alvo: Vetor3, polo: Vetor3,
                         l1: Double, l2: Double, minimo: Double, maximo: Double) -> Resultado {
        let braco = alvo - cabeca
        let distanciaAlvo = braco.comprimento
        // d = |T - S| limitado a [minimo, maximo].
        let d = min(max(distanciaAlvo, minimo), maximo)
        // u = direcao do braco; se S == T, usa a direcao do polo.
        let u = distanciaAlvo > 1e-9 ? braco * (1 / distanciaAlvo) : normalizar(polo)

        // Teorema dos cossenos: a = distancia ao longo de u ate o pe da junta,
        // h = distancia perpendicular (altura do triangulo).
        let a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
        let h = max(0.0, l1 * l1 - a * a).squareRoot()
        // p = polo sem a componente em u, normalizado (plano do elco).
        let p = normalizar(polo - u * (polo.x * u.x + polo.y * u.y + polo.z * u.z))
        let lado = p.comprimento > 1e-9 ? p : perpendicularA(u)

        return Resultado(junta: cabeca + u * a + lado * h, ponta: cabeca + u * d)
    }

    private static func normalizar(_ v: Vetor3) -> Vetor3 {
        let c = v.comprimento
        return c > 1e-9 ? Vetor3(v.x / c, v.y / c, v.z / c) : .zero
    }

    /// Eixo unitario perpendicular a u, para quando o polo e paralelo ao braco.
    private static func perpendicularA(_ u: Vetor3) -> Vetor3 {
        let referencia = abs(u.x) < 0.9 ? Vetor3(1, 0, 0) : Vetor3(0, 1, 0)
        return normalizar(cruz(u, referencia))
    }

    private static func cruz(_ a: Vetor3, _ b: Vetor3) -> Vetor3 {
        Vetor3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
    }
}

/// Os tres numeros do braco: L1, L2 e onde o punho fica entre eles.
struct ComprimentosBraco {
    var l1: Double           // ombro -> cotovelo (m)
    var l2: Double           // cotovelo -> mao (m)
    var fracaoPunho: Double  // punho entre cotovelo e mao (0...1)

    /// Abertura entre os dois elcos com o cotovelo no limite de flexao (160°).
    static let aberturaMinima = 20.0

    /// Distancia ombro->mao com o cotovelo a 160° de flexao.
    var distanciaMinima: Double {
        (l1 * l1 + l2 * l2 - 2 * l1 * l2 * cos(ComprimentosBraco.aberturaMinima * .pi / 180)).squareRoot()
    }

    /// Distancia ombro->mao com o braco quase reto (nunca exato: h > 0).
    var alcanceMaximo: Double { l1 + l2 - 0.0001 }

    /// As medidas de hoje: antebraço 0.26 + mao 0.09, punho reto.
    static let padrao = ComprimentosBraco(l1: 0.29, l2: 0.35, fracaoPunho: 0.26 / 0.35)

    /// Do corpo em uso: L1 = |cotovelo|, L2 = |punho| + |mao|, fracao = |punho|/L2.
    static func doEsqueleto(_ esqueleto: Esqueleto, ladoE: Bool) -> ComprimentosBraco {
        let cotovelo = ladoE ? Ponto.cotoveloE : Ponto.cotoveloD
        let punho = ladoE ? Ponto.punhoE : Ponto.punhoD
        let mao = ladoE ? Ponto.maoE : Ponto.maoD
        let antebraco = esqueleto.proporcoes.deslocamento(punho).comprimento
        let l2 = antebraco + esqueleto.proporcoes.deslocamento(mao).comprimento
        return ComprimentosBraco(
            l1: esqueleto.proporcoes.deslocamento(cotovelo).comprimento,
            l2: l2,
            fracaoPunho: l2 > 1e-9 ? antebraco / l2 : 1)
    }
}