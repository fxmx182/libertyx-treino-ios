import Foundation

/// Esqueleto do avatar: transforma uma Pose nas posicoes 3D de todos os
/// pontos (cinematica direta). So matematica, sem desenho.
public struct Esqueleto {
    public static let padrao = Esqueleto()

    /// Medidas do corpo (vazio = as de hoje).
    public var proporcoes: Proporcoes

    public init(proporcoes: Proporcoes = .padrao) {
        self.proporcoes = proporcoes
    }

    /// Altura do quadril em pe com as pernas retas: com a raiz aqui, o pe
    /// fica no chao sem o corpo flutuar.
    public var alturaQuadril: Double {
        -(proporcoes.deslocamento(.coxaE).y + proporcoes.deslocamento(.joelhoE).y +
          proporcoes.deslocamento(.tornozeloE).y + proporcoes.deslocamento(.calcanharE).y)
    }

    /// Posicao da raiz (quadril) no repouso deste corpo.
    public var raizPadrao: Vetor3 { Vetor3(0, alturaQuadril, 0) }

    /// Repouso com a raiz na altura do quadril deste corpo.
    public func poseRepouso() -> Pose { Pose(raizPosicao: raizPadrao) }

    /// Pares pai -> filho para desenhar (todos os pontos que tem pai).
    public static let segmentos: [(Ponto, Ponto)] = Ponto.allCases
        .compactMap { ponto -> (Ponto, Ponto)? in
            guard let pai = ponto.pai else { return nil }
            return (pai, ponto)
        }

    /// Posicao no mundo de TODOS os pontos, dado o angulos de cada articulacao.
    public func posicoes(_ pose: Pose) -> [Ponto: Vetor3] {
        // Percorre Ponto.allCases: o pai sempre vem antes do filho na ordem.
        var posicoes: [Ponto: Vetor3] = [:]
        var rotacoesAcumuladas: [Ponto: Rotacao] = [:]

        for ponto in Ponto.allCases {
            let local = rotacaoLocal(ponto, pose: pose)
            if let pai = ponto.pai {
                let rotPai = rotacoesAcumuladas[pai]!
                posicoes[ponto] = posicoes[pai]! + rotPai(proporcoes.deslocamento(ponto))
                // Rotacao acumulada = rotacao do proprio ponto PRIMEIRO,
                // depois a acumulada do pai (cinematica direta).
                rotacoesAcumuladas[ponto] = ponto.giratorio
                    ? { v in rotacoesAcumuladas[pai]!(local(v)) }
                    : rotacoesAcumuladas[pai]
            } else {
                // Raiz: comeca em raizPosicao com a rotacao raizRotacao.
                posicoes[ponto] = pose.raizPosicao
                rotacoesAcumuladas[ponto] = local
            }
        }
        return posicoes
    }

    // Uma rotacao e uma funcao Rotacao = (Vetor3) -> Vetor3.
    typealias Rotacao = (Vetor3) -> Vetor3

    /// Rotacoes acumuladas da raiz ate cada ponto (inclusive), para a pose.
    func rotacoes(_ pose: Pose) -> [Ponto: Rotacao] {
        var acumuladas: [Ponto: Rotacao] = [:]
        for ponto in Ponto.allCases {
            let local = rotacaoLocal(ponto, pose: pose)
            if let pai = ponto.pai {
                let rotPai = acumuladas[pai]!
                acumuladas[ponto] = ponto.giratorio ? { v in rotPai(local(v)) } : rotPai
            } else {
                acumuladas[ponto] = local
            }
        }
        return acumuladas
    }

    /// Rotacao local da articulacao: R = R_flexao · R_abducao · R_rotacao,
    // aplicada ao vetor do filho primeiro pela rotacao, depois abducao,
    // depois flexao. Eixos do referencial do pai. Sinais anatomicos por
    // articulacao; o lado D espelha abducao e rotacao.
    func rotacaoLocal(_ ponto: Ponto, pose: Pose) -> Rotacao {
        rotacaoLocal(ponto, pose.angulosDe(ponto))
    }

    func rotacaoLocal(_ ponto: Ponto, _ angulos: Angulos) -> Rotacao {
        if !ponto.giratorio { return { $0 } }

        let flexao = angulos.flexao * sinalDeFlexao(ponto)
        let abducao = angulos.abducao * sinalDeAbducao(ponto)
        let rotacao = angulos.rotacao * sinalDeRotacao(ponto)

        // Angulos estao em GRAUS: converte para radianos.
        let f = flexao * .pi / 180
        let a = abducao * .pi / 180
        let r = rotacao * .pi / 180

        let rx: Rotacao = { v in Vetor3(v.x, v.y * cos(f) - v.z * sin(f), v.y * sin(f) + v.z * cos(f)) }
        let rz: Rotacao = { v in Vetor3(v.x * cos(a) + v.y * sin(a), -v.x * sin(a) + v.y * cos(a), v.z) }
        let ry: Rotacao = { v in Vetor3(v.x * cos(r) + v.z * sin(r), v.y, -v.x * sin(r) + v.z * cos(r)) }

        return { v in rx(rz(ry(v))) }
    }

    /// Abducao + = para o lado de fora nos membros (E em +X, D em -X) e
    /// para a esquerda (+X) no tronco. Espelhado entre os lados.
    func sinalDeAbducao(_ ponto: Ponto) -> Double {
        ponto.sinalDeLadoE ? -1 : 1
    }

    /// Rotacao + = para a esquerda no tronco; rotacao externa nos membros
    /// (E em +X, D em -X). Espelhado entre os lados.
    func sinalDeRotacao(_ ponto: Ponto) -> Double {
        ponto.sinalDeLadoD ? -1 : 1
    }

    /// Sinal interno de cada articulacao para a flexao (+ = para a frente
    // conforme a tarefa 002, secao 4). Os segmentos que apontam para baixo
    // (bracos, coxa, tornozelo) invertem o giro; joelho nao.
    func sinalDeFlexao(_ ponto: Ponto) -> Double {
        switch ponto {
        case .quadril, .coluna, .peito, .pescoco, .joelhoE, .joelhoD:
            return 1
        case .ombroE, .cotoveloE, .punhoE, .ombroD, .cotoveloD, .punhoD,
             .coxaE, .coxaD, .tornozeloE, .tornozeloD:
            return -1
        default:
            return 1
        }
    }
}

extension Ponto {
    /// True se o ponto e do lado esquerdo do avatar (x positivo).
    var sinalDeLadoE: Bool {
        switch self {
        case .ombroE, .cotoveloE, .punhoE, .maoE, .coxaE, .joelhoE, .tornozeloE, .calcanharE, .pontaPeE:
            return true
        default:
            return false
        }
    }

    /// True se o ponto e do lado direito do avatar (x negativo).
    var sinalDeLadoD: Bool {
        switch self {
        case .ombroD, .cotoveloD, .punhoD, .maoD, .coxaD, .joelhoD, .tornozeloD, .calcanharD, .pontaPeD:
            return true
        default:
            return false
        }
    }
}