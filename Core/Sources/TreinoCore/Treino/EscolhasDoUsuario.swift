import Foundation

/// Uma lista montada pela pessoa ("Treino A"): só os ids, na ordem que ela quer.
public struct ListaDeExercicios: Codable, Identifiable, Equatable {
    public static let nomePadrao = "Minha lista"

    public let id: UUID
    public internal(set) var nome: String
    public internal(set) var exercicios: [String]

    public init(id: UUID = UUID(), nome: String, exercicios: [String] = []) {
        self.id = id
        self.nome = ListaDeExercicios.arrumar(nome)
        self.exercicios = exercicios
    }

    /// Sem espaço nas pontas, no máximo 40 letras; vazio vira "Minha lista".
    static func arrumar(_ nome: String) -> String {
        let limpo = nome.trimmingCharacters(in: .whitespacesAndNewlines)
        return limpo.isEmpty ? nomePadrao : String(limpo.prefix(40))
    }
}

/// O que a pessoa escolheu do catálogo: as listas dela e o que ela ocultou.
///
/// Ocultar só tira do catálogo (cartões e busca): uma lista que tem o exercício
/// continua com ele, e o histórico também.
public struct EscolhasDoUsuario: Codable, Equatable {
    public private(set) var listas: [ListaDeExercicios]
    public private(set) var ocultos: Set<String>

    public init(listas: [ListaDeExercicios] = [], ocultos: Set<String> = []) {
        self.listas = listas
        self.ocultos = ocultos
    }

    public init(from decoder: Decoder) throws {
        let chaves = try decoder.container(keyedBy: CodingKeys.self)
        listas = try chaves.decodeIfPresent([ListaDeExercicios].self, forKey: .listas) ?? []
        ocultos = try chaves.decodeIfPresent(Set<String>.self, forKey: .ocultos) ?? []
    }

    // MARK: - Listas

    public func lista(_ id: UUID) -> ListaDeExercicios? {
        return listas.first { $0.id == id }
    }

    @discardableResult
    public mutating func criarLista(nome: String) -> ListaDeExercicios {
        let nova = ListaDeExercicios(nome: nome)
        listas.append(nova)
        return nova
    }

    /// Nome vazio não muda nada (a pessoa apagou o texto e confirmou).
    public mutating func renomearLista(_ id: UUID, para nome: String) {
        let vazio = nome.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        guard !vazio, let posicao = posicaoDaLista(id) else { return }
        listas[posicao].nome = ListaDeExercicios.arrumar(nome)
    }

    public mutating func apagarLista(_ id: UUID) {
        listas.removeAll { $0.id == id }
    }

    /// Põe no fim da lista, ou tira se já estava.
    public mutating func alternar(_ exercicio: String, naLista id: UUID) {
        guard let posicao = posicaoDaLista(id) else { return }
        if listas[posicao].exercicios.contains(exercicio) {
            listas[posicao].exercicios.removeAll { $0 == exercicio }
        } else {
            listas[posicao].exercicios.append(exercicio)
        }
    }

    /// Troca de lugar com o vizinho `vizinho` (o de cima ou o de baixo na tela).
    /// Por id, e não por índice: a tela pula ids que saíram do catálogo.
    public mutating func trocar(_ exercicio: String, com vizinho: String, naLista id: UUID) {
        guard let posicao = posicaoDaLista(id),
              let um = listas[posicao].exercicios.firstIndex(of: exercicio),
              let outro = listas[posicao].exercicios.firstIndex(of: vizinho) else { return }
        listas[posicao].exercicios.swapAt(um, outro)
    }

    private func posicaoDaLista(_ id: UUID) -> Int? {
        return listas.firstIndex { $0.id == id }
    }

    // MARK: - Ocultos

    public func estaOculto(_ exercicio: String) -> Bool {
        return ocultos.contains(exercicio)
    }

    public mutating func ocultar(_ exercicios: [String]) {
        ocultos.formUnion(exercicios)
    }

    public mutating func mostrar(_ exercicios: [String]) {
        ocultos.subtract(exercicios)
    }

    public mutating func mostrarTodos() {
        ocultos = []
    }

    /// Só os que não estão ocultos, na mesma ordem.
    public func visiveis(_ exercicios: [Exercicio]) -> [Exercicio] {
        return exercicios.filter { !ocultos.contains($0.id) }
    }
}

public extension Catalogo {
    /// Os exercícios da lista, na ordem dela (ignora id que saiu do catálogo).
    func exerciciosDa(lista: ListaDeExercicios) -> [Exercicio] {
        return lista.exercicios.compactMap { exercicio(id: $0) }
    }
}
