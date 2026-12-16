# Tarefa 003 — Animação do avatar, catálogo de exercícios e prévia em PNG

Depende da tarefa 002 (`Esqueleto`, `Pose`, `Angulos`, `Ponto`, `Vetor3`).
Use EXATAMENTE os nomes abaixo. Tudo `public`. Código em
`Core/Sources/TreinoCore/Avatar/` e `Core/Sources/TreinoCore/Catalogo/`.

## 1. Animação — `Avatar/Animacao.swift`

Uma animação é UMA repetição do exercício, em loop, descrita por quadros-chave.

```swift
public enum Ancora: String, Codable { case pes, maos, livre }

public struct QuadroAnimacao: Codable, Equatable {
    public var t: Double                      // 0...1 (fração da repetição)
    public var raizPosicao: Vetor3?           // só usada com âncora .livre (padrão (0, 0.95, 0))
    public var raizRotacao: Angulos?          // padrão .zero
    public var articulacoes: [Ponto: Angulos] // no JSON: objeto com nomes de Ponto, ex. {"joelhoE": [90]}
    public init(t: Double, raizPosicao: Vetor3? = nil, raizRotacao: Angulos? = nil, articulacoes: [Ponto: Angulos] = [:])
}

public enum TipoObjeto: String, Codable, CaseIterable { case barra, halter, kettlebell, banco, barraFixa, puxador }

public struct ObjetoCena: Codable, Equatable {
    public var tipo: TipoObjeto
    public var presoEm: [Ponto]?   // objetos que se movem com o corpo (ex.: barra em [maoE, maoD]; halter em [maoE])
    public var posicao: Vetor3?    // objetos fixos no mundo (ex.: banco, barra fixa)
    public var tamanho: Vetor3?    // largura, altura, profundidade em metros (opcional)
}

public struct Animacao: Codable, Equatable {
    public var duracao: Double            // segundos por repetição, > 0
    public var espelhar: Bool             // padrão true no JSON
    public var ancora: Ancora             // padrão .pes no JSON
    public var posicaoAncora: Vetor3?     // usada com .maos
    public var quadros: [QuadroAnimacao]
    public var objetos: [ObjetoCena]      // padrão [] no JSON
    public func pose(em tempo: Double) -> Pose
    public func posicoes(em tempo: Double, esqueleto: Esqueleto = .padrao) -> [Ponto: Vetor3]
    public func validar() -> [String]     // lista de problemas; vazia = ok
}
```

Regras:
- **Chaves desconhecidas em `articulacoes` são erro de decodificação** (um
  erro de digitação como `"joelhE"` tem de falhar ao carregar, não ser ignorado).
  `quadril` como chave também é erro (use `raizRotacao`).
- `pose(em:)`: `tempo` em segundos; faz loop (`tempo` módulo `duracao`, também
  para tempo negativo). Converte em fração `f` = 0...1. Acha os dois quadros
  vizinhos (o último quadro volta para o primeiro no loop) e interpola cada
  ângulo com suavização `s = u*u*(3 - 2*u)` (u = progresso linear entre os
  dois quadros). Articulação ausente num quadro = 0 naquele quadro.
- **Espelhar**: se `espelhar == true`, toda articulação do lado E que não tem
  valor do lado D no MESMO quadro é copiada para o D (mesmos ângulos — os
  sinais anatômicos da tarefa 002 já cuidam do espelho).
- `posicoes(em:)`: calcula as posições da pose e aplica a âncora:
  - `.pes`: desloca o corpo inteiro para que o ponto mais baixo entre
    `calcanharE`, `calcanharD`, `pontaPeE`, `pontaPeD` fique em y = 0, e o meio
    entre `calcanharE` e `calcanharD` fique em x = 0, z = −0.05.
    (Assim quem escreve um agachamento só mexe nos ângulos e os pés ficam
    parados no chão.)
  - `.maos`: desloca o corpo para que o meio entre `maoE` e `maoD` fique em
    `posicaoAncora` (barra fixa, por exemplo).
  - `.livre`: usa a `raizPosicao` interpolada dos quadros (com a mesma suavização).
- `validar()` devolve um texto por problema:
  - `duracao <= 0`; nenhum quadro; `t` fora de 0...1, fora de ordem ou repetido;
    primeiro quadro com `t` diferente de 0;
  - `.maos` sem `posicaoAncora`;
  - ângulo fora do limite anatômico (graus, vale para E e D), checado em cada quadro:
    | ponto | flexão | abdução | rotação |
    |---|---|---|---|
    | coluna, peito | −30...60 | −30...30 | −45...45 |
    | pescoco | −40...60 | −30...30 | −60...60 |
    | ombro | −60...180 | −30...180 | −90...90 |
    | cotovelo | 0...150 | 0...0 | −90...90 |
    | punho | −70...70 | −25...25 | 0...0 |
    | coxa | −30...130 | −30...60 | −45...45 |
    | joelho | 0...150 | 0...0 | 0...0 |
    | tornozelo | −50...30 | −20...20 | 0...0 |
  - com âncora `.pes` ou `.maos`: algum ponto do corpo abaixo de y = −0.01 em
    qualquer um de 24 instantes igualmente espaçados da repetição.
  Cada texto diz o quadro (`t`), o ponto e o valor. Ex.:
  `"t=0.5: joelhoE flexão 170 fora de 0...150"`.

## 2. Catálogo — `Catalogo/Exercicio.swift`

```swift
public enum GrupoMuscular: String, Codable, CaseIterable {
    case peito, costas, ombros, biceps, triceps, antebraco, abdomen, obliquos,
         lombar, trapezio, quadriceps, posteriores, gluteos, panturrilhas, adutores, abdutores
    public var nome: String { get }   // nome em pt-BR para a tela ("Peito", "Posteriores de coxa"...)
}
public enum Equipamento: String, Codable, CaseIterable {
    case barra, halter, maquina, polia, pesoCorporal, kettlebell, elastico, barraFixa, banco
    public var nome: String { get }
}
public enum Nivel: String, Codable, CaseIterable { case iniciante, intermediario, avancado }

public struct Exercicio: Codable, Identifiable, Equatable {
    public var id: String                    // = nome do arquivo sem .json, ex. "agachamento-livre"
    public var nome: String                  // pt-BR
    public var musculosPrimarios: [GrupoMuscular]
    public var musculosSecundarios: [GrupoMuscular]
    public var equipamentos: [Equipamento]
    public var nivel: Nivel
    public var execucao: [String]            // passo a passo, frases curtas
    public var dicas: [String]               // como fazer certo
    public var errosComuns: [String]
    public var respiracao: String
    public var animacao: Animacao
}

public struct Catalogo {
    public var exercicios: [Exercicio]       // ordenados por nome
    public init(exercicios: [Exercicio])
    public static func carregar(pasta: URL) throws -> Catalogo   // lê todos os *.json da pasta
    public func exercicio(id: String) -> Exercicio?
    public func buscar(texto: String = "", grupo: GrupoMuscular? = nil, equipamento: Equipamento? = nil) -> [Exercicio]
}
```
- `carregar` falha (lança erro com o nome do arquivo) se um JSON não decodificar
  ou se o `id` for diferente do nome do arquivo.
- `buscar`: texto ignora maiúsculas e acentos ("supino" acha "Supino", "rosca
  direta" acha "Rosca Direta", "agachamento" acha "Agachamento"); grupo casa com
  primários OU secundários; filtros combinam com E.

## 3. Prévia em PNG (para conferir o movimento sem iPhone)

a) Alvo executável `previa` no `Package.swift` (depende de `TreinoCore`),
   em `Core/Sources/previa/main.swift`. Uso:
   `previa <arquivo.json> [quadros=8]` → imprime em stdout um JSON:
   ```json
   {"id": "...", "nome": "...", "problemas": ["..."],
    "segmentos": [["quadril","coluna"], ...],
    "quadros": [{"t": 0.0, "pontos": {"quadril": [x,y,z], ...},
                 "objetos": [{"tipo": "barra", "pontos": [[x,y,z],[x,y,z]]}]}]}
   ```
   (`problemas` = `validar()`; objeto preso em 2 pontos → os 2 pontos; em 1
   ponto → 1; objeto fixo → `posicao`.)

b) `ferramentas/previa.py` (Python 3 + matplotlib, já instalado em `.venv/`):
   lê esse JSON da entrada padrão e salva um PNG com duas linhas de quadros:
   em cima vista de LADO (eixo horizontal = Z, vertical = Y), embaixo vista de
   FRENTE (horizontal = X, vertical = Y). Mesma escala em todos os quadros,
   linha do chão em y = 0, lado E em azul e D em vermelho, tronco/cabeça em
   cinza escuro, cabeça como círculo, objetos em preto grosso (banco como
   retângulo), `t=` em cima de cada quadro, e a lista de problemas em vermelho
   no rodapé (ou "sem problemas" em verde).

c) `ferramentas/previa.sh <Dados/exercicios/x.json> [quadros]`: roda o
   executável no mesmo Docker do `testar.sh` (mesmo cache de build), passa a
   saída para `.venv/bin/python ferramentas/previa.py` e salva em
   `previas/<id>.png`. Imprime o caminho do PNG e os problemas.

## 4. Primeiro exercício de exemplo

Crie `Dados/exercicios/agachamento-livre.json` (agachamento livre com barra
nas costas) só para provar o formato: âncora `.pes`, espelhar, barra presa em
`[maoE, maoD]`, 3 quadros (t 0 em pé, t 0.5 embaixo, t 1 em pé). Rode a prévia
e OLHE o PNG (use a ferramenta Read no PNG). Não precisa estar perfeito — a
biomecânica fina vem na próxima tarefa — mas tem de passar no `validar()`.

## 5. Testes

`AnimacaoTests.swift` e `CatalogoTests.swift`: interpolação (meio do caminho
com suavização dá o valor do meio; loop e tempo negativo), espelho, chave
desconhecida falha, âncora `.pes` deixa o pé mais baixo em y=0 e os calcanhares
centrados, âncora `.maos`, cada regra do `validar()`, busca sem acento, carregar
o `agachamento-livre.json` real (o teste acha a pasta `Dados/exercicios`
subindo a partir de `#filePath`) e checar que `validar()` é vazio.

`ferramentas/testar.sh` tem de passar inteiro (tarefas 001 e 002 também).

## Entrega

`tarefas/003-relatorio.md` como manda o CLAUDE.md, com o caminho do PNG gerado.
