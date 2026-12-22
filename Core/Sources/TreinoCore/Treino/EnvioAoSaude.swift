import Foundation

/// A opção "Enviar treinos para o Saúde" e até onde ela já enviou.
///
/// Uma visita que cresce (mais um exercício) termina mais tarde que `enviadoAte`
/// e volta a ficar pendente; o App troca o treino antigo dela pelo novo.
public struct EnvioAoSaude: Codable, Equatable {
    public private(set) var ligado: Bool
    /// O fim da última visita já gravada no Saúde.
    public private(set) var enviadoAte: Date

    public init() {
        ligado = false
        enviadoAte = .distantPast
    }

    /// Liga a partir de hoje: treinos de outros dias não são enviados.
    public mutating func ligar(em agora: Date, calendario: Calendar = Calendar(identifier: .gregorian)) {
        ligado = true
        enviadoAte = calendario.startOfDay(for: agora)
    }

    public mutating func desligar() {
        ligado = false
    }

    /// O que falta mandar, do mais antigo para o mais novo.
    public func pendentes(_ historico: Historico) -> [VisitaAcademia] {
        guard ligado else { return [] }
        return historico.visitas().filter { $0.fim > enviadoAte }
    }

    /// A visita está no Saúde. A marca nunca anda para trás.
    public mutating func marcarEnviada(_ visita: VisitaAcademia) {
        enviadoAte = max(enviadoAte, visita.fim)
    }
}
