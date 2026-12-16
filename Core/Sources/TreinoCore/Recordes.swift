import Foundation

/// Melhores números de uma pessoa num exercício.
public struct Recordes: Equatable {
    public var maiorPeso: Double?      // maior peso numa série válida
    public var melhorUmRM: Double?     // maior 1RM estimado (Epley) numa série válida
    public var maiorVolumeSerie: Double?

    public init(maiorPeso: Double? = nil, melhorUmRM: Double? = nil, maiorVolumeSerie: Double? = nil) {
        self.maiorPeso = maiorPeso
        self.melhorUmRM = melhorUmRM
        self.maiorVolumeSerie = maiorVolumeSerie
    }
}

/// Vasculha todos os treinos e devolve os recordes do exercício pedido.
/// Série válida: concluída, não aquecimento, peso e repetições positivos.
public func calcularRecordes(exercicioID: String, treinos: [Treino]) -> Recordes {
    var maiorPeso: Double?
    var maiorVolume: Double?
    var maiorUmRM: Double?

    for treino in treinos {
        for exercicio in treino.exercicios where exercicio.exercicioID == exercicioID {
            for serie in exercicio.series {
                guard serie.concluida, serie.tipo != .aquecimento,
                      serie.peso > 0, serie.repeticoes > 0 else { continue }

                if maiorPeso == nil || serie.peso > maiorPeso! { maiorPeso = serie.peso }

                let volume = serie.volume
                if maiorVolume == nil || volume > maiorVolume! { maiorVolume = volume }

                let umRM = estimarUmRM(peso: serie.peso, repeticoes: serie.repeticoes, formula: .epley)
                if let umRM, maiorUmRM == nil || umRM > maiorUmRM! { maiorUmRM = umRM }
            }
        }
    }

    return Recordes(maiorPeso: maiorPeso, melhorUmRM: maiorUmRM, maiorVolumeSerie: maiorVolume)
}