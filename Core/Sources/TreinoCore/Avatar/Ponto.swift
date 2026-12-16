import Foundation

/// Pontos do corpo do avatar. Sufixo E = lado esquerdo (x positivo),
/// D = lado direito (x negativo).
public enum Ponto: String, Codable, CaseIterable {
    case quadril, coluna, peito, pescoco, cabeca, topoCabeca
    case ombroE, cotoveloE, punhoE, maoE
    case ombroD, cotoveloD, punhoD, maoD
    case coxaE, joelhoE, tornozeloE, calcanharE, pontaPeE
    case coxaD, joelhoD, tornozeloD, calcanharD, pontaPeD

    /// Ponto pai na cadeia. nil só para o quadril (raiz).
    public var pai: Ponto? {
        switch self {
        case .quadril: return nil
        case .coluna: return .quadril
        case .peito: return .coluna
        case .pescoco: return .peito
        case .cabeca: return .pescoco
        case .topoCabeca: return .cabeca
        case .ombroE, .ombroD: return .peito
        case .cotoveloE, .cotoveloD: return self.ombro
        case .punhoE, .punhoD: return self.cotovelo
        case .maoE, .maoD: return self.punho
        case .coxaE, .coxaD: return .quadril
        case .joelhoE, .joelhoD: return self.coxa
        case .tornozeloE, .tornozeloD: return self.joelho
        case .calcanharE, .calcanharD, .pontaPeE, .pontaPeD: return self.tornozelo
        }
    }

    /// True se o ponto tem angulos proprios (gira o segmento e tudo depois dele).
    public var giratorio: Bool {
        switch self {
        case .quadril, .coluna, .peito, .pescoco,
             .ombroE, .cotoveloE, .punhoE, .ombroD, .cotoveloD, .punhoD,
             .coxaE, .joelhoE, .tornozeloE, .coxaD, .joelhoD, .tornozeloD:
            return true
        case .cabeca, .topoCabeca, .maoE, .maoD,
             .calcanharE, .pontaPeE, .calcanharD, .pontaPeD:
            return false
        }
    }

    /// Posicao em relacao ao pai na postura de repouso.
    public var deslocamento: Vetor3 {
        switch self {
        case .quadril: return .zero
        case .coluna: return Vetor3(0, 0.12, 0)
        case .peito: return Vetor3(0, 0.20, 0)
        case .pescoco: return Vetor3(0, 0.21, 0)
        case .cabeca: return Vetor3(0, 0.12, 0.02)
        case .topoCabeca: return Vetor3(0, 0.15, 0)
        case .ombroE: return Vetor3(0.19, 0.17, 0)
        case .cotoveloE: return Vetor3(0, -0.29, 0)
        case .punhoE: return Vetor3(0, -0.26, 0)
        case .maoE: return Vetor3(0, -0.09, 0)
        case .coxaE: return Vetor3(0.09, -0.05, 0)
        case .joelhoE: return Vetor3(0, -0.42, 0)
        case .tornozeloE: return Vetor3(0, -0.40, 0)
        case .calcanharE: return Vetor3(0, -0.08, -0.05)
        case .pontaPeE: return Vetor3(0, -0.08, 0.17)
        // O lado D repete o do E trocando o sinal de x.
        case .ombroD: return Vetor3(-0.19, 0.17, 0)
        case .cotoveloD: return Vetor3(0, -0.29, 0)
        case .punhoD: return Vetor3(0, -0.26, 0)
        case .maoD: return Vetor3(0, -0.09, 0)
        case .coxaD: return Vetor3(-0.09, -0.05, 0)
        case .joelhoD: return Vetor3(0, -0.42, 0)
        case .tornozeloD: return Vetor3(0, -0.40, 0)
        case .calcanharD: return Vetor3(0, -0.08, -0.05)
        case .pontaPeD: return Vetor3(0, -0.08, 0.17)
        }
    }

    // Helpers privados: o mesmo lado, independentemente de E ou D.
    private var ombro: Ponto { self == .cotoveloE || self == .punhoE || self == .maoE || self == .calcanharE || self == .pontaPeE ? .ombroE : .ombroD }
    private var cotovelo: Ponto { self == .punhoE || self == .maoE || self == .calcanharE || self == .pontaPeE ? .cotoveloE : .cotoveloD }
    private var coxa: Ponto { self == .joelhoE || self == .tornozeloE || self == .calcanharE || self == .pontaPeE ? .coxaE : .coxaD }
    private var joelho: Ponto { self == .tornozeloE || self == .calcanharE || self == .pontaPeE ? .joelhoE : .joelhoD }
    private var tornozelo: Ponto { self == .calcanharE || self == .pontaPeE ? .tornozeloE : .tornozeloD }
    private var punho: Ponto { self == .maoE ? .punhoE : .punhoD }
}