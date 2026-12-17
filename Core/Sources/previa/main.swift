import Foundation
import TreinoCore

// Uso: previa <arquivo.json> [quadros=8] [proporcoes-<corpo>.json]
//   -> JSON da prévia no stdout. Sem o terceiro argumento, o corpo de hoje.

func falhar(_ mensagem: String) -> Never {
    FileHandle.standardError.write(Data(("previa: " + mensagem + "\n").utf8))
    exit(1)
}

let argumentos = CommandLine.arguments
guard argumentos.count >= 2 else { falhar("uso: previa <arquivo.json> [quadros=8] [proporcoes.json]") }
let caminho = URL(fileURLWithPath: argumentos[1])
let numeroQuadros = argumentos.count >= 3 ? (Int(argumentos[2]) ?? 8) : 8
guard numeroQuadros > 0 else { falhar("número de quadros deve ser > 0") }

// Corpo medido (opcional): um `proporcoes-<corpo>.json` do Blender.
var proporcoes = Proporcoes.padrao
if argumentos.count >= 4 {
    let url = URL(fileURLWithPath: argumentos[3])
    do {
        proporcoes = try Proporcoes.carregar(url: url)
    } catch {
        falhar("não foi possível ler \(url.lastPathComponent): \(error.localizedDescription)")
    }
}
let esqueleto = Esqueleto(proporcoes: proporcoes)

let exercicio: Exercicio
do {
    exercicio = try JSONDecoder().decode(Exercicio.self, from: Data(contentsOf: caminho))
} catch {
    falhar("não foi possível ler \(caminho.lastPathComponent): \(error.localizedDescription)")
}

// A prévia precisa da animação; exercício sem ela não tem o que desenhar.
guard let animacao = exercicio.animacao else {
    falhar("\(caminho.lastPathComponent): o exercício não tem animação")
}

var quadrosJson: [[String: Any]] = []
for i in 0..<numeroQuadros {
    let fracao = Double(i) / Double(numeroQuadros)
    let instante = fracao * animacao.duracao
    let posicoes = animacao.posicoes(em: instante, esqueleto: esqueleto)
    var pontosJson: [String: [Double]] = [:]
    for (ponto, posicao) in posicoes {
        pontosJson[ponto.rawValue] = [posicao.x, posicao.y, posicao.z]
    }
    var objetosJson: [[String: Any]] = []
    for objeto in animacao.objetos {
        var alvos: [Vetor3] = []
        if let presos = objeto.presoEm, !presos.isEmpty {
            alvos = presos.map { posicoes[$0]! }
        } else if let posicao = objeto.posicao {
            alvos = [posicao]
        }
        objetosJson.append([
            "tipo": objeto.tipo.rawValue,
            "pontos": alvos.map { [$0.x, $0.y, $0.z] },
        ])
    }
    quadrosJson.append(["t": fracao, "pontos": pontosJson, "objetos": objetosJson])
}

let saida: [String: Any] = [
    "id": exercicio.id,
    "nome": exercicio.nome,
    "problemas": animacao.validar(esqueleto: esqueleto),
    "segmentos": Esqueleto.segmentos.map { [$0.0.rawValue, $0.1.rawValue] },
    "quadros": quadrosJson,
]
let dados = try JSONSerialization.data(withJSONObject: saida, options: [.prettyPrinted])
print(String(decoding: dados, as: UTF8.self))