import Foundation

/// Uma ida à academia: séries feitas perto umas das outras, de um ou mais
/// exercícios. É o que vai ao app Saúde como UM treino (e aparece no Fitness).
public struct VisitaAcademia: Identifiable, Equatable {
    /// Sai da primeira série: não muda quando a visita ganha mais exercícios.
    public let id: String
    public let inicio: Date
    /// A hora da última série.
    public let fim: Date
    public let exercicios: Int
    public let series: Int

    public var duracao: TimeInterval { fim.timeIntervalSince(inicio) }

    /// Mais que isto sem nenhuma série = outra visita.
    public static let intervaloMaximo: TimeInterval = 60 * 60
    /// Quanto do tempo antes da primeira série conta (exercício aberto muito
    /// antes de começar não estica o treino).
    public static let preparoMaximo: TimeInterval = 5 * 60
    /// Uma série só não vira um treino de 0 segundos.
    public static let duracaoMinima: TimeInterval = 60

    /// Quilocalorias ATIVAS estimadas (o gasto acima do repouso).
    ///
    /// Musculação moderada vale 3,5 MET; tirando 1 MET do repouso sobram 2,5 kcal
    /// por quilo por hora. `nil` sem peso no perfil: melhor nada do que inventar.
    public func caloriasAtivas(pesoKg: Double?) -> Double? {
        guard let pesoKg, (20...400).contains(pesoKg) else { return nil }
        return 2.5 * pesoKg * duracao / 3600
    }
}

extension Historico {
    /// Todas as visitas, da mais antiga para a mais nova.
    ///
    /// Olha a hora das SÉRIES, não a duração do registro: um exercício deixado
    /// aberto por horas não vira um treino de horas.
    public func visitas() -> [VisitaAcademia] {
        var pontos: [PontoDaVisita] = []
        for registro in registros where registro.data > RegistroDeExercicio.semData {
            let abertura = registro.data.addingTimeInterval(-max(0, registro.duracao))
            for serie in registro.series {
                pontos.append(PontoDaVisita(registro: registro.id, exercicio: registro.exercicioID,
                                            numero: serie.numero, hora: serie.horario,
                                            abertura: abertura))
            }
        }
        // Empate na hora: desempata sempre do mesmo jeito, senão o `id` mudaria.
        pontos.sort {
            ($0.hora, $0.registro.uuidString, $0.numero) < ($1.hora, $1.registro.uuidString, $1.numero)
        }

        var visitas: [VisitaAcademia] = []
        var atual: [PontoDaVisita] = []
        for ponto in pontos {
            if let ultimo = atual.last,
               ponto.hora.timeIntervalSince(ultimo.hora) > VisitaAcademia.intervaloMaximo {
                visitas.append(Self.fechar(atual))
                atual = []
            }
            atual.append(ponto)
        }
        if !atual.isEmpty { visitas.append(Self.fechar(atual)) }
        return visitas
    }

    private static func fechar(_ pontos: [PontoDaVisita]) -> VisitaAcademia {
        let primeiro = pontos[0]
        let fim = pontos[pontos.count - 1].hora
        let limite = primeiro.hora.addingTimeInterval(-VisitaAcademia.preparoMaximo)
        var inicio = min(primeiro.hora, max(primeiro.abertura, limite))
        if fim.timeIntervalSince(inicio) < VisitaAcademia.duracaoMinima {
            inicio = fim.addingTimeInterval(-VisitaAcademia.duracaoMinima)
        }
        return VisitaAcademia(id: "\(primeiro.registro.uuidString)-\(primeiro.numero)",
                              inicio: inicio, fim: fim,
                              exercicios: Set(pontos.map(\.exercicio)).count,
                              series: pontos.count)
    }
}

/// Uma série solta na linha do tempo, com o registro de onde veio.
private struct PontoDaVisita {
    let registro: UUID
    let exercicio: String
    let numero: Int
    let hora: Date
    /// Quando a pessoa abriu o exercício.
    let abertura: Date
}
