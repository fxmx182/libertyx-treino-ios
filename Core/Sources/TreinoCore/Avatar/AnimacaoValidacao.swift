import Foundation

/// Limites anatômicos de cada articulação, em graus.
struct Limites {
    var flexao: ClosedRange<Double>
    var abducao: ClosedRange<Double>
    var rotacao: ClosedRange<Double>

    init(_ flexao: ClosedRange<Double>, _ abducao: ClosedRange<Double>, _ rotacao: ClosedRange<Double>) {
        self.flexao = flexao
        self.abducao = abducao
        self.rotacao = rotacao
    }

    static func de(_ ponto: Ponto) -> Limites {
        switch ponto {
        case .coluna, .peito: return Limites(-30...60, -30...30, -45...45)
        case .pescoco: return Limites(-40...60, -30...30, -60...60)
        case .ombroE, .ombroD: return Limites(-60...180, -30...180, -90...90)
        case .cotoveloE, .cotoveloD: return Limites(0...160, 0...0, -90...90)
        case .punhoE, .punhoD: return Limites(-70...70, -25...25, 0...0)
        case .coxaE, .coxaD: return Limites(-30...130, -30...60, -45...45)
        case .joelhoE, .joelhoD: return Limites(0...150, 0...0, 0...0)
        case .tornozeloE, .tornozeloD: return Limites(-50...30, -20...20, 0...0)
        default: return Limites(-1e9...1e9, -1e9...1e9, -1e9...1e9)
        }
    }
}

/// Número curto para mensagens: %g (0.5 vira "0.5", 170 vira "170").
func numeroCurto(_ valor: Double) -> String { String(format: "%g", valor) }

extension Animacao {
    /// Lista de problemas da animação; vazia = ok. `esqueleto` = corpo medido.
    public func validar(esqueleto: Esqueleto = .padrao) -> [String] {
        var problemas: [String] = []
        if duracao <= 0 {
            problemas.append("duracao \(numeroCurto(duracao)) deve ser > 0")
            return problemas
        }
        if quadros.isEmpty {
            problemas.append("nenhum quadro")
            return problemas
        }

        var anterior: Double?
        for (i, quadro) in quadros.enumerated() {
            if quadro.t < 0 || quadro.t > 1 {
                problemas.append("t=\(numeroCurto(quadro.t)) fora de 0...1")
            }
            if let ant = anterior {
                if quadro.t < ant {
                    problemas.append("t=\(numeroCurto(quadro.t)) fora de ordem (depois de t=\(numeroCurto(ant)))")
                }
                if quadro.t == ant {
                    problemas.append("t=\(numeroCurto(quadro.t)) repetido")
                }
            }
            if i == 0 && quadro.t != 0 {
                problemas.append("primeiro quadro com t=\(numeroCurto(quadro.t)), esperado 0")
            }
            anterior = quadro.t
            for ponto in Ponto.allCases {
                guard let angulos = quadro.articulacoes[ponto] else { continue }
                problemas.append(contentsOf: checarAngulos(quadro.t, ponto, angulos))
            }
        }

        if ancora == .maos && posicaoAncora == nil {
            problemas.append("ancora .maos sem posicaoAncora")
        }
        if ancora == .pes || ancora == .maos {
            problemas.append(contentsOf: checarChao(esqueleto: esqueleto))
        }
        return problemas
    }

    private func checarAngulos(_ t: Double, _ ponto: Ponto, _ angulos: Angulos) -> [String] {
        let limites = Limites.de(ponto)
        var problemas: [String] = []
        for (nome, valor, faixa) in [("flexão", angulos.flexao, limites.flexao),
                                     ("abdução", angulos.abducao, limites.abducao),
                                     ("rotação", angulos.rotacao, limites.rotacao)] {
            if !faixa.contains(valor) {
                problemas.append("t=\(numeroCurto(t)): \(ponto) \(nome) \(numeroCurto(valor)) fora de \(numeroCurto(faixa.lowerBound))...\(numeroCurto(faixa.upperBound))")
            }
        }
        return problemas
    }

    /// Em 24 instantes da repetição, algum ponto do corpo abaixo do chão?
    private func checarChao(esqueleto: Esqueleto) -> [String] {
        var problemas: [String] = []
        for i in 0..<24 {
            let instante = duracao * Double(i) / 24.0
            let posicoes = posicoes(em: instante, esqueleto: esqueleto)
            for ponto in Ponto.allCases {
                let posicao = posicoes[ponto]!
                if posicao.y < -0.01 {
                    problemas.append("t=\(numeroCurto(Double(i) / 24.0)): \(ponto) abaixo do chão (y = \(numeroCurto(posicao.y)))")
                }
            }
        }
        return problemas
    }
}