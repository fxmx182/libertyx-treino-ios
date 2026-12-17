import Foundation

/// Todos os exercícios já realizados, do mais novo para o mais antigo.
public struct Historico: Codable, Equatable {
    public var registros: [RegistroDeExercicio]

    public init(registros: [RegistroDeExercicio] = []) {
        self.registros = registros
    }

    /// Guarda um registro mantendo a ordem do mais novo para o mais antigo.
    public mutating func adicionar(_ registro: RegistroDeExercicio) {
        let posicao = registros.firstIndex { $0.data < registro.data } ?? registros.endIndex
        registros.insert(registro, at: posicao)
    }

    /// Agrupa por dia do calendário, dia mais novo primeiro; dentro do dia,
    /// também do mais novo para o mais antigo.
    public func porDia(calendario: Calendar = Calendar(identifier: .gregorian)) -> [(dia: Date, registros: [RegistroDeExercicio])] {
        var porChave: [Date: [RegistroDeExercicio]] = [:]
        for registro in registros.sorted(by: { $0.data > $1.data }) {
            let dia = calendario.startOfDay(for: registro.data)
            porChave[dia, default: []].append(registro)
        }
        return porChave.keys.sorted(by: >).map { (dia: $0, registros: porChave[$0]!) }
    }

    /// Registros de um dia, do mais novo para o mais antigo.
    public func feitosNoDia(_ dia: Date, calendario: Calendar = Calendar(identifier: .gregorian)) -> [RegistroDeExercicio] {
        return registros
            .filter { calendario.isDate($0.data, inSameDayAs: dia) }
            .sorted(by: { $0.data > $1.data })
    }

    /// Quantos dias seguidos têm pelo menos 1 registro, contando de `ate`
    /// (se `ate` não tem registro, a ponta é o dia anterior, se tiver).
    public func diasSeguidos(ate dia: Date, calendario: Calendar = Calendar(identifier: .gregorian)) -> Int {
        var dias: Set<Date> = []
        for registro in registros { dias.insert(calendario.startOfDay(for: registro.data)) }

        var ponta = calendario.startOfDay(for: dia)
        if !dias.contains(ponta) {
            ponta = diaAnterior(ponta, calendario)
            guard dias.contains(ponta) else { return 0 }
        }
        var sequencia = 0
        while dias.contains(ponta) {
            sequencia += 1
            ponta = diaAnterior(ponta, calendario)
        }
        return sequencia
    }

    /// O último registro do exercício (para sugerir peso e repetição).
    public func ultimoRegistro(de exercicioID: String) -> RegistroDeExercicio? {
        return registros.filter { $0.exercicioID == exercicioID }
            .max(by: { $0.data < $1.data })
    }

    // MARK: - Arquivo

    public func codificar() throws -> Data {
        let codificador = JSONEncoder()
        codificador.dateEncodingStrategy = .iso8601
        return try codificador.encode(self)
    }

    public static func decodificar(_ dados: Data) throws -> Historico {
        let decodificador = JSONDecoder()
        decodificador.dateDecodingStrategy = .iso8601
        return try decodificador.decode(Historico.self, from: dados)
    }

    /// Um dia antes no calendário (com o relógio, para dias com mudança de horário).
    private func diaAnterior(_ dia: Date, _ calendario: Calendar) -> Date {
        return calendario.date(byAdding: .day, value: -1, to: dia) ?? dia.addingTimeInterval(-86_400)
    }
}