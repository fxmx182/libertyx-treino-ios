import Foundation

/// Coleção de exercícios, ordenada por nome, com busca sem acento.
public struct Catalogo {
    public var exercicios: [Exercicio]

    public init(exercicios: [Exercicio]) {
        self.exercicios = exercicios.sorted { $0.nome < $1.nome }
    }

    /// Lê todos os *.json da pasta. Falha com o nome do arquivo se o JSON não
    /// decodificar ou se o id for diferente do nome do arquivo.
    public static func carregar(pasta: URL) throws -> Catalogo {
        let arquivos = try FileManager.default
            .contentsOfDirectory(at: pasta, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        var exercicios: [Exercicio] = []
        for arquivo in arquivos {
            let id = arquivo.deletingPathExtension().lastPathComponent
            let dados: Data
            do {
                dados = try Data(contentsOf: arquivo)
            } catch {
                throw erro("\(id).json: não foi possível ler o arquivo (\(error.localizedDescription))")
            }
            let exercicio: Exercicio
            do {
                exercicio = try JSONDecoder().decode(Exercicio.self, from: dados)
            } catch {
                throw erro("\(id).json: JSON inválido (\(error.localizedDescription))")
            }
            if exercicio.id != id {
                throw erro("\(id).json: id do exercício é \"\(exercicio.id)\", esperado \"\(id)\"")
            }
            exercicios.append(exercicio)
        }
        return Catalogo(exercicios: exercicios)
    }

    public func exercicio(id: String) -> Exercicio? {
        exercicios.first { $0.id == id }
    }

    /// Busca: texto ignora maiúsculas e acentos; grupo casa com primários OU
    /// secundários; os filtros combinam com E.
    public func buscar(texto: String = "", grupo: GrupoMuscular? = nil, equipamento: Equipamento? = nil) -> [Exercicio] {
        let buscado = normalizar(texto)
        return exercicios.filter { exercicio in
            (buscado.isEmpty || normalizar(exercicio.nome).contains(buscado))
                && (grupo == nil
                    || exercicio.musculosPrimarios.contains(grupo!)
                    || exercicio.musculosSecundarios.contains(grupo!))
                && (equipamento == nil || exercicio.equipamentos.contains(equipamento!))
        }
    }

    private static func erro(_ mensagem: String) -> NSError {
        NSError(domain: "TreinoCore.Catalogo", code: 1, userInfo: [NSLocalizedDescriptionKey: mensagem])
    }
}

/// Minúsculas sem acento: "Rosca Direta" e "rosca direta" ficam iguais.
func normalizar(_ texto: String) -> String {
    let mapa: [Character: Character] = [
        "á": "a", "à": "a", "ã": "a", "â": "a", "ä": "a",
        "é": "e", "è": "e", "ê": "e", "ë": "e",
        "í": "i", "ì": "i", "î": "i", "ó": "o", "ò": "o", "ô": "o", "õ": "o",
        "ú": "u", "ù": "u", "û": "u", "ü": "u", "ç": "c",
    ]
    return String(texto.lowercased().map { mapa[$0] ?? $0 })
}