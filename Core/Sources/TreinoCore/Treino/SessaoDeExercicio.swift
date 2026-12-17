import Foundation

/// A sessão de um exercício: a pessoa toca num botão a cada série, o app conta
/// o descanso (padrão 60 s) entre elas e, na última, mostra "Exercício realizado".
///
/// Nada de `Date()` dentro do Core: quem manda o tempo é quem chama, com `em:`.
/// Assim o descanso continua certo mesmo se o app ficou em segundo plano.
public struct SessaoDeExercicio: Codable, Equatable {
    /// Onde a sessão está.
    public enum Fase: String, Codable, Equatable {
        case emSerie        // fazendo a série
        case descansando    // contando o descanso
        case realizado      // acabou, sem descanso no fim
    }

    public let exercicioID: String
    /// Quantas séries a sessão quer (1...20).
    public private(set) var totalDeSeries: Int
    /// Só as séries já concluídas, em ordem.
    public private(set) var series: [SerieFeita]
    public private(set) var fase: Fase
    public private(set) var descansoPadrao: TimeInterval
    /// Quando o descanso em curso começou. `nil` fora do descanso.
    public private(set) var inicioDoDescanso: Date?
    /// Quando o descanso acaba. `nil` fora do descanso.
    public private(set) var fimDoDescanso: Date?
    /// 1ª série concluída — ou o toque em "começar".
    public private(set) var inicio: Date?
    public private(set) var fim: Date?

    public init(exercicioID: String, totalDeSeries: Int, descanso: TimeInterval, inicio: Date? = nil) {
        self.exercicioID = exercicioID
        self.totalDeSeries = min(20, max(1, totalDeSeries))
        self.series = []
        self.fase = .emSerie
        self.descansoPadrao = max(0, descanso)
        self.inicioDoDescanso = nil
        self.fimDoDescanso = nil
        self.inicio = inicio
        self.fim = nil
    }

    /// Número da série em curso (1-based).
    public var serieAtual: Int {
        get { min(series.count + 1, totalDeSeries) }
    }

    public var exercicioTerminado: Bool { get { fase == .realizado } }

    // MARK: - Séries

    /// Conclui a série em curso. Só faz sentido em `.emSerie`: em `.descansando`
    /// e `.realizado` é um nada (o App troca o botão nesses casos).
    public mutating func concluirSerie(repeticoes: Int? = nil, peso: Double? = nil, em agora: Date) {
        guard fase == .emSerie else { return }
        if inicio == nil { inicio = agora }
        series.append(SerieFeita(numero: series.count + 1, repeticoes: repeticoes, peso: peso, horario: agora))
        if series.count >= totalDeSeries {
            fase = .realizado
            fim = agora
            inicioDoDescanso = nil
            fimDoDescanso = nil
        } else {
            fase = .descansando
            inicioDoDescanso = agora
            fimDoDescanso = agora.addingTimeInterval(descansoPadrao)
        }
    }

    /// Tira a última série e volta para `.emSerie` (vale de `.realizado`).
    public mutating func desfazerUltimaSerie(em agora: Date) {
        guard !series.isEmpty else { return }
        series.removeLast()
        fase = .emSerie
        inicioDoDescanso = nil
        fimDoDescanso = nil
        fim = nil
    }

    /// Troca o total de séries. Fica entre `max(1, series.count)` e 20; se as
    /// séries já feitas cobrem o novo total, a sessão termina (em `.emSerie` e
    /// durante o `.descansando`).
    public mutating func mudarTotalDeSeries(_ novoTotal: Int, em agora: Date) {
        let total = min(20, max(max(1, series.count), novoTotal))
        guard total != totalDeSeries else { return }
        totalDeSeries = total
        if (fase == .emSerie || fase == .descansando), series.count >= total {
            fase = .realizado
            fim = agora
            inicioDoDescanso = nil
            fimDoDescanso = nil
        }
    }

    /// Dá para fazer uma série a mais? (`.realizado` e o total abaixo do limite).
    public var podeMaisUmaSerie: Bool {
        get { fase == .realizado && totalDeSeries < 20 }
    }

    /// "Fazer mais uma série": sai do `.realizado` somando 1 no total e voltando
    /// para `.emSerie`. As séries feitas e o `inicio` continuam valendo.
    public mutating func fazerMaisUmaSerie(em agora: Date) {
        guard podeMaisUmaSerie else { return }
        totalDeSeries += 1
        fase = .emSerie
        fim = nil
        inicioDoDescanso = nil
        fimDoDescanso = nil
    }

    // MARK: - Descanso

    /// Quanto dura o descanso em curso (`fim - início`); `nil` fora do descanso.
    /// Com "+15"/"−15" o fim muda e a duração acompanha — o anel usa isso.
    public var duracaoDoDescanso: TimeInterval? {
        get {
            guard let inicioDoDescanso, let fimDoDescanso else { return nil }
            return max(0, fimDoDescanso.timeIntervalSince(inicioDoDescanso))
        }
    }

    /// Segundos que faltam do descanso; 0 fora dele.
    public func restanteDoDescanso(em agora: Date) -> TimeInterval {
        guard fase == .descansando, let termino = fimDoDescanso else { return 0 }
        return max(0, termino.timeIntervalSince(agora))
    }

    /// Chamado a cada tique: se o descanso acabou, volta para `.emSerie`.
    public mutating func atualizar(em agora: Date) {
        guard fase == .descansando, let termino = fimDoDescanso else { return }
        if agora >= termino {
            fase = .emSerie
            inicioDoDescanso = nil
            fimDoDescanso = nil
        }
    }

    /// Pula o descanso: volta para `.emSerie` na hora.
    public mutating func pularDescanso(em agora: Date) {
        guard fase == .descansando else { return }
        fase = .emSerie
        inicioDoDescanso = nil
        fimDoDescanso = nil
    }

    /// Soma (ou desconta) no descanso EM CURSO. Nunca passa de 0; se chegar a 0,
    /// volta para `.emSerie`.
    public mutating func ajustarDescanso(segundos: TimeInterval, em agora: Date) {
        guard fase == .descansando, let termino = fimDoDescanso else { return }
        let novoFim = termino.addingTimeInterval(segundos)
        if novoFim <= agora {
            fase = .emSerie
            inicioDoDescanso = nil
            fimDoDescanso = nil
        } else {
            fimDoDescanso = novoFim
        }
    }

    // MARK: - Resumo

    public var resumo: ResumoDoExercicio {
        get {
            let repeticoes = series.reduce(0) { $0 + ($1.repeticoes ?? 0) }
            let volume = series.reduce(0.0) { $0 + ($1.volume ?? 0) }
            let duracao: TimeInterval?
            if let inicio, let fim { duracao = fim.timeIntervalSince(inicio) } else { duracao = nil }
            return ResumoDoExercicio(series: series.count, repeticoes: repeticoes,
                                     volume: volume, duracao: duracao)
        }
    }
}