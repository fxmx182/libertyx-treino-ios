import Foundation

/// O que a tela sugere para a série em curso (repetições e peso em kg).
///
/// Cada campo pode faltar: em exercício de tempo não há peso e em peso do corpo
/// a repetição pode nem ser contada. O campo fica vazio e a pessoa decide.
public struct SugestaoDeSerie: Equatable {
    public var repeticoes: Int?
    public var peso: Double?

    public init(repeticoes: Int?, peso: Double?) {
        self.repeticoes = repeticoes
        self.peso = peso
    }
}

/// De onde vêm os números sugeridos: a última série da sessão manda; o que faltar
/// nela vem da última série do último registro do exercício no histórico.
public enum SugestaoDeSeries {
    public static func de(anterior: SerieFeita?, historico: RegistroDeExercicio?) -> SugestaoDeSerie {
        let doHistorico = historico?.series.last
        return SugestaoDeSerie(repeticoes: anterior?.repeticoes ?? doHistorico?.repeticoes,
                               peso: anterior?.peso ?? doHistorico?.peso)
    }

    /// Atalho para a sessão: usa a última série feita (se houver).
    public static func daSessao(_ sessao: SessaoDeExercicio,
                                historico: RegistroDeExercicio?) -> SugestaoDeSerie {
        return de(anterior: sessao.series.last, historico: historico)
    }
}