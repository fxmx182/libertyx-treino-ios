import Foundation

/// Um exercício já realizado, guardado no histórico.
public struct RegistroDeExercicio: Codable, Identifiable, Equatable {
    public var id: UUID
    public var exercicioID: String
    /// Nome na hora de fazer (o catálogo pode renomear depois).
    public var nomeDoExercicio: String
    public var data: Date
    public var series: [SerieFeita]
    /// Quanto tempo levou (`fim - inicio` da sessão); 0 se a sessão não tinha `inicio`.
    public var duracao: TimeInterval

    public init(id: UUID = UUID(), exercicioID: String, nomeDoExercicio: String, data: Date,
                series: [SerieFeita], duracao: TimeInterval) {
        self.id = id
        self.exercicioID = exercicioID
        self.nomeDoExercicio = nomeDoExercicio
        self.data = data
        self.series = series
        self.duracao = duracao
    }

    /// Nasce de uma sessão realizada. `data` é o `fim` da sessão (ou, se faltar,
    /// o horário da última série). Sessão sem nada gravado fica com `semData`.
    public init(sessao: SessaoDeExercicio, nome: String) {
        self.init(id: UUID(),
                  exercicioID: sessao.exercicioID,
                  nomeDoExercicio: nome,
                  data: sessao.fim ?? sessao.series.last?.horario ?? sessao.inicio ?? RegistroDeExercicio.semData,
                  series: sessao.series,
                  duracao: sessao.resumo.duracao ?? 0)
    }

    /// Data usada quando a sessão não tem nenhuma data.
    public static let semData = Date(timeIntervalSince1970: 0)
}