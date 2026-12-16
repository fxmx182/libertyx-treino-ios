import Foundation

/// Situação do cronômetro de descanso.
public enum EstadoCronometro: Equatable {
    case parado
    case rodando
    case pausado
}

/// Cronômetro de descanso sem `Timer`: quem pergunta sempre passa a data atual.
///
/// Em `.rodando` guardamos duas coisas: quando o descanso (re)começou e quanto
/// faltava nesse momento. Assim pausar congela o resto e retomar continua de onde
/// parou, sem mexer na `duracao` original.
public struct CronometroDescanso: Equatable {
    public private(set) var duracao: TimeInterval
    public private(set) var estado: EstadoCronometro

    /// Quando o descanso começou (ou reiniciou). Só faz sentido em `.rodando`.
    private var inicio: Date?
    /// Quanto faltava no instante `inicio`.
    private var restanteNoInicio: TimeInterval
    /// O que faltava no momento da pausa.
    private var restantePausado: TimeInterval
    /// Pular deixa o restante em 0 até o próximo `iniciar`.
    private var pulado: Bool

    public init(duracao: TimeInterval) {
        self.duracao = max(0, duracao)
        self.estado = .parado
        self.inicio = nil
        self.restanteNoInicio = max(0, duracao)
        self.restantePausado = 0
        self.pulado = false
    }

    public mutating func iniciar(em agora: Date) {
        inicio = agora
        restanteNoInicio = duracao
        estado = .rodando
        pulado = false
    }

    public mutating func pausar(em agora: Date) {
        guard estado == .rodando else { return }
        restantePausado = restante(em: agora)
        estado = .pausado
    }

    public mutating func retomar(em agora: Date) {
        guard estado == .pausado else { return }
        inicio = agora
        restanteNoInicio = max(0, restantePausado)
        estado = .rodando
    }

    public mutating func ajustar(segundos: TimeInterval, em agora: Date) {
        duracao = max(0, duracao + segundos)
        switch estado {
        case .rodando:
            restanteNoInicio = max(0, restante(em: agora) + segundos)
            inicio = agora
        case .pausado:
            restantePausado = max(0, restantePausado + segundos)
        case .parado:
            break  // em `.parado` o restante é a própria duração
        }
        pulado = false
    }

    public mutating func pular() {
        estado = .parado
        inicio = nil
        restantePausado = 0
        pulado = true
    }

    public func restante(em agora: Date) -> TimeInterval {
        switch estado {
        case .parado:
            return pulado ? 0 : duracao
        case .rodando:
            guard let inicio else { return duracao }
            return max(0, restanteNoInicio - agora.timeIntervalSince(inicio))
        case .pausado:
            return max(0, restantePausado)
        }
    }

    public func terminou(em agora: Date) -> Bool {
        return estado == .rodando && restante(em: agora) == 0
    }

    /// Data em que o descanso chega a 0, para agendar a notificação. `nil` se não está rodando.
    public func horarioDoFim() -> Date? {
        guard estado == .rodando, let quandoComecou = inicio else { return nil }
        return quandoComecou.addingTimeInterval(restanteNoInicio)
    }
}