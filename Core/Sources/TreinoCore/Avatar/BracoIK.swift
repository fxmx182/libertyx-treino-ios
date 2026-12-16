import Foundation

/// Cinematica inversa de UM braco (ombro + cotovelo) para a mao chegar no alvo.
/// Deterministico: semente geometrica + busca por coordenadas (pattern search),
/// poucas dezenas de iteracoes, respeitando os limites de `validar()`.
struct BracoIK {
    let e: Esqueleto
    let ombro: Ponto            // .ombroE ou .ombroD
    let ombroPos: Vetor3        // no mundo JAancorado
    let rPeito: Esqueleto.Rotacao // rotacao do peito (ancora e translacao)
    let punho: Angulos          // angulos do punho (fixos, do quadro)
    let cotoveloRotacao: Double // rotacao do cotovelo (fixa, do quadro)
    let alvo: Vetor3            // alvo no mundo
    let cotoveloDirMundo: Vetor3 // para onde o cotovelo aponta, no mundo
    let ladoE: Bool

    // Comprimentos dos elcos do braco (repouso): ombro->cotovelo e cotovelo->mao.
    private let l1 = Ponto.cotoveloE.deslocamento.comprimento       // 0.29
    private let l2 = (Ponto.punhoE.deslocamento + Ponto.maoE.deslocamento).comprimento // 0.35

    private var alcanceMaximo: Double { l1 + l2 }

    /// Resultado: angulos de ombro e cotovelo e as posicoes de cotovelo/punho/mao.
    struct Resultado { var ombro: Angulos; var cotovelo: Angulos
        var cotoveloPos: Vetor3; var punhoPos: Vetor3; var mao: Vetor3 }

    // Aliasing de um passo de teste: [flexao, abducao, rotacao] do ombro e
    // flexao do cotovelo, todos em graus.
    private typealias Param = (Double, Double, Double, Double)

    func resolver() -> Resultado {
        let limitesOmbro = Limites.de(ombro)
        let limitesCotovelo = Limites.de(.cotoveloE)

        func fk(_ p: Param) -> (cotovelo: Vetor3, punho: Vetor3, mao: Vetor3) {
            let lo = e.rotacaoLocal(ombro, Angulos(p.0, p.1, p.2))
            let rob: Esqueleto.Rotacao = { v in rPeito(lo(v)) }
            let cot = ombroPos + rob(Ponto.cotoveloE.deslocamento)
            let lc = e.rotacaoLocal(.cotoveloE, Angulos(p.3, 0, cotoveloRotacao))
            let rco: Esqueleto.Rotacao = { v in rob(lc(v)) }
            let pun = cot + rco(Ponto.punhoE.deslocamento)
            let lp = e.rotacaoLocal(.punhoE, punho)
            let rpun: Esqueleto.Rotacao = { v in rco(lp(v)) }
            return (cot, pun, pun + rpun(Ponto.maoE.deslocamento))
        }

        func custo(_ p: Param) -> Double {
            let (cot, _, mao) = fk(p)
            var c = mao.distancia(ate: alvo) * mao.distancia(ate: alvo)
            let eixo = BracoIK.normalizar(alvo - ombroPos)
            let off = cot - ombroPos
            let perp = off - eixo * (off.x * eixo.x + off.y * eixo.y + off.z * eixo.z)
            let desejado = BracoIK.normalizar(cotoveloDirMundo)
            let desejadoPerp = desejado - eixo * (desejado.x * eixo.x + desejado.y * eixo.y + desejado.z * eixo.z)
            if perp.comprimento > 1e-4 && desejadoPerp.comprimento > 1e-4 {
                let n = BracoIK.normalizar(perp)
                let dot = n.x * desejadoPerp.x / desejadoPerp.comprimento
                    + n.y * desejadoPerp.y / desejadoPerp.comprimento
                    + n.z * desejadoPerp.z / desejadoPerp.comprimento
                c += 0.05 * (1 - dot)   // desempate: cotovelo do lado indicado
            }
            return c
        }

        // Semente: ombro aponta para o alvo; cotovelo fecha pelo cosseno.
        var p = semente(limitesOmbro, limitesCotovelo)
        var melhor = custo(p)
        var passo = 12.0
        let passoMinimo = 0.03
        var iter = 0
        while passo > passoMinimo && iter < 60 {
            iter += 1
            var melhorou = false
            for k in 0..<4 {
                for sinal in [1.0, -1.0] {
                    let q = self.avancar(p, k, passo * sinal, limitesOmbro, limitesCotovelo)
                    let cq = custo(q)
                    if cq < melhor - 1e-12 { melhor = cq; p = q; melhorou = true }
                }
            }
            if !melhorou { passo *= 0.5 }
        }

        let (cot, pun, mao) = fk(p)
        return Resultado(
            ombro: Angulos(p.0, p.1, p.2),
            cotovelo: Angulos(p.3, 0, cotoveloRotacao),
            cotoveloPos: cot, punhoPos: pun, mao: mao)
    }

    /// Semente geometrica: ombro mira o alvo (inversao do giro do braco) e o
    /// cotovelo fecha pelo cosseno dos lei para a distancia do alvo.
    private func semente(_ lo: Limites, _ lc: Limites) -> Param {
        let d = alvo - ombroPos
        let dist = d.comprimento
        let alcance = min(dist, alcanceMaximo)
        // Mira do braco no referencial do peito.
        let ex = rPeito(Vetor3(1, 0, 0))
        let ey = rPeito(Vetor3(0, 1, 0))
        let ez = rPeito(Vetor3(0, 0, 1))
        let w = Vetor3(d.x * ex.x + d.y * ex.y + d.z * ex.z,
                       d.x * ey.x + d.y * ey.y + d.z * ey.z,
                       d.x * ez.x + d.y * ez.y + d.z * ez.z)
        let wn = BracoIK.normalizar(w)
        let sinalF = e.sinalDeFlexao(ombro)
        let sinalA = e.sinalDeAbducao(ombro)
        let sinA = max(-1, min(1, -wn.x))
        let a = asin(sinA)                         // abducao (rad), cos a >= 0
        let f = atan2(-wn.z, -wn.y)                // flexao (rad)
        let flexao = clamp(f * 180 / .pi / sinalF, lo.flexao)
        let abducao = clamp(a * 180 / .pi / sinalA, lo.abducao)
        // Fechamento do cotovelo (graus): 0 = reto.
        let cosPhi = (l1 * l1 + l2 * l2 - alcance * alcance) / (2 * l1 * l2)
        let phi = acos(max(-1, min(1, cosPhi)))
        let flexaoCotovelo = clamp((180 - phi * 180 / .pi), lc.flexao)
        return (flexao, abducao, 0, flexaoCotovelo)
    }

    private func avancar(_ p: Param, _ k: Int, _ delta: Double, _ lo: Limites, _ lc: Limites) -> Param {
        switch k {
        case 0: return (clamp(p.0 + delta, lo.flexao), p.1, p.2, p.3)
        case 1: return (p.0, clamp(p.1 + delta, lo.abducao), p.2, p.3)
        case 2: return (p.0, p.1, clamp(p.2 + delta, lo.rotacao), p.3)
        default: return (p.0, p.1, p.2, clamp(p.3 + delta, lc.flexao))
        }
    }

    private func clamp(_ v: Double, _ faixa: ClosedRange<Double>) -> Double {
        min(max(v, faixa.lowerBound), faixa.upperBound)
    }

    private static func normalizar(_ v: Vetor3) -> Vetor3 {
        let c = v.comprimento
        return c > 1e-9 ? Vetor3(v.x / c, v.y / c, v.z / c) : .zero
    }
}