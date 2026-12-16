import Foundation

/// O pe no chao (tarefa 007e2): num corpo NAO padrao, se no movimento aprovado
/// (`D`) um pe esta apoiado (menor y de calcanhar/ponta <= 0,01) e no corpo
/// ele ficou fora (acima de 0,01 ou abaixo de -0,01), a perna e corrigida com
/// IK de dois ossos: o quadril fica fixo, o joelho dobra para o lado do
/// joelho de `D` e o tornozelo vai para a posicao do tornozelo de `D`.
/// Reaproveita a matematica do IK (`IkDoisEtcossos`); os brazos nao mudam.
extension Esqueleto {
    /// Comprimentos da perna do corpo: coxa = quadril->joelho, canela =
    /// joelho->tornozelo (a ponta do IK e o tornozelo).
    struct ComprimentosPerna {
        var l1: Double  // quadril -> joelho (m)
        var l2: Double  // joelho -> tornozelo (m)

        static func doEsqueleto(_ corpo: Esqueleto, ladoE: Bool) -> ComprimentosPerna {
            let joelho = ladoE ? Ponto.joelhoE : Ponto.joelhoD
            let tornozelo = ladoE ? Ponto.tornozeloE : Ponto.tornozeloD
            return ComprimentosPerna(
                l1: corpo.proporcoes.deslocamento(joelho).comprimento,
                l2: corpo.proporcoes.deslocamento(tornozelo).comprimento)
        }
    }
}

/// Perna apoiada no corpo (mundo ja ancorado).
struct PernaApoiada {
    let quadril: Vetor3    // onde o quadril do corpo fica (fixo)
    let alvo: Vetor3       // onde o tornozelo do corpo tem de ir
    let polo: Vetor3       // para onde o joelho dobra (o do lado em D)
    let comprimentos: Esqueleto.ComprimentosPerna

    /// Junta e ponta do IK (joelho e tornozelo no mundo).
    func resolver() -> IkDoisEtcossos.Resultado {
        IkDoisEtcossos.resolver(cabeca: quadril, alvo: alvo, polo: polo,
                                l1: comprimentos.l1, l2: comprimentos.l2,
                                minimo: 1e-4,
                                maximo: comprimentos.l1 + comprimentos.l2 - 0.0001)
    }
}

extension Animacao {
    /// Pe no chao (007e2): se em `D` um pe esta apoiado (menor y de
    /// calcanhar/ponta <= 0,01) e no corpo ficou fora (acima de 0,01 ou
    /// abaixo de -0,01), corrige a perna com IK de dois ossos (quadril fixo;
    /// joelho para o lado do joelho de `D`) para o tornozelo ir ao de `D`.
    /// O pe (calcanhar/ponta) segue rigidamente com o tornozelo novo.
    func pesNoChao(_ posicoes: [Ponto: Vetor3], _ tempo: Double,
                   esqueleto: Esqueleto) -> [Ponto: Vetor3] {
        let D = self.posicoes(em: tempo, esqueleto: .padrao)
        var saida = posicoes
        for ladoE in [true, false] {
            let coxa = ladoE ? Ponto.coxaE : Ponto.coxaD
            let pe = ladoE ? [Ponto.calcanharE, Ponto.pontaPeE]
                           : [Ponto.calcanharD, Ponto.pontaPeD]
            guard let maisBaixoD = (pe.map { D[$0]!.y }).min(), maisBaixoD <= 0.01 else { continue }
            guard let maisBaixoCorpo = (pe.map { posicoes[$0]!.y }).min(),
                  maisBaixoCorpo > 0.01 || maisBaixoCorpo < -0.01 else { continue }
            let ik = PernaApoiada(quadril: posicoes[coxa]!, alvo: D[pe[0].tornozeloDoPe]!,
                                  polo: D[pe[0].joelhoDoPe]! - D[coxa]!,
                                  comprimentos: Esqueleto.ComprimentosPerna
                                      .doEsqueleto(esqueleto, ladoE: ladoE))
            let r = ik.resolver()
            let delta = r.ponta - posicoes[pe[0].tornozeloDoPe]!
            saida[pe[0].joelhoDoPe] = r.junta
            saida[pe[0].tornozeloDoPe] = r.ponta
            for p in pe { saida[p] = posicoes[p]! + delta }
        }
        return saida
    }
}

extension Ponto {
    /// O tornozelo e o joelho deste ponto do pe (calcanhar/ponta).
    var tornozeloDoPe: Ponto { sinalDeLadoE ? .tornozeloE : .tornozeloD }
    var joelhoDoPe: Ponto { sinalDeLadoE ? .joelhoE : .joelhoD }
}