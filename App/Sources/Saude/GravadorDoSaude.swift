import Foundation
import HealthKit
import TreinoCore

/// A conversa com o HealthKit: pedir a permissão e gravar uma visita como um
/// treino de musculação. Só ESCREVE; o app não lê nada do Saúde.
struct GravadorDoSaude {
    private let loja = HKHealthStore()
    private let treino = HKObjectType.workoutType()
    private let energia = HKQuantityType(.activeEnergyBurned)

    static var existe: Bool { HKHealthStore.isHealthDataAvailable() }

    /// A pessoa deixou gravar treinos? (As calorias são opcionais.)
    var podeGravar: Bool { loja.authorizationStatus(for: treino) == .sharingAuthorized }

    /// A pessoa respondeu que não? (Diferente de ainda não ter respondido.)
    var recusado: Bool { loja.authorizationStatus(for: treino) == .sharingDenied }

    /// Abre a folha do iOS (só na primeira vez; depois ela não aparece mais).
    func pedirPermissao() async throws {
        try await loja.requestAuthorization(toShare: [treino, energia], read: [])
    }

    /// Grava a visita no lugar da versão anterior dela, se já existia.
    ///
    /// Treino no Saúde não se edita: apaga o antigo e grava de novo. Se cair no
    /// meio, a visita continua pendente e a próxima vez refaz tudo sem repetir.
    func gravar(_ visita: VisitaAcademia, pesoKg: Double?) async throws {
        try await apagar(visita)

        let configuracao = HKWorkoutConfiguration()
        configuracao.activityType = .traditionalStrengthTraining
        configuracao.locationType = .indoor
        let construtor = HKWorkoutBuilder(healthStore: loja, configuration: configuracao, device: .local())
        try await construtor.beginCollection(at: visita.inicio)
        try await construtor.addMetadata([
            HKMetadataKeyExternalUUID: visita.id,
            HKMetadataKeyIndoorWorkout: true,
            HKMetadataKeyWorkoutBrandName: "LibertyX Treino",
        ])
        if loja.authorizationStatus(for: energia) == .sharingAuthorized,
           let calorias = visita.caloriasAtivas(pesoKg: pesoKg) {
            let amostra = HKQuantitySample(type: energia,
                                           quantity: HKQuantity(unit: .kilocalorie(), doubleValue: calorias),
                                           start: visita.inicio, end: visita.fim,
                                           metadata: [HKMetadataKeyExternalUUID: visita.id])
            try await construtor.addSamples([amostra])
        }
        try await construtor.endCollection(at: visita.fim)
        _ = try await construtor.finishWorkout()
    }

    /// Tira a versão anterior da visita (o HealthKit só apaga o que é deste app).
    private func apagar(_ visita: VisitaAcademia) async throws {
        let daVisita = HKQuery.predicateForObjects(withMetadataKey: HKMetadataKeyExternalUUID,
                                                   allowedValues: [visita.id])
        for tipo in [treino, energia] as [HKSampleType]
        where loja.authorizationStatus(for: tipo) == .sharingAuthorized {
            do {
                _ = try await loja.deleteObjects(of: tipo, predicate: daVisita)
            } catch let erro as HKError where erro.code == .errorNoData {
                // Não havia versão anterior.
            }
        }
    }
}
