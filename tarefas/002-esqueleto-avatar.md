# Tarefa 002 — Esqueleto do avatar (cinemática direta) no Core

O app não usa fotos: cada exercício é mostrado por um **avatar 3D animado**
(um boneco de cápsulas e esferas). O boneco é descrito por ângulos nas
articulações. Esta tarefa cria a matemática que transforma ângulos em posições
3D dos pontos do corpo. Nada de desenho aqui: só `Foundation`, em `Core/`.

Use EXATAMENTE os nomes abaixo. Tudo `public`. Arquivos em
`Core/Sources/TreinoCore/Avatar/`, testes em `Core/Tests/TreinoCoreTests/EsqueletoTests.swift`.

## Sistema de coordenadas

Metros. **Y para cima**, **Z para a frente** (para onde o avatar olha),
**X para a esquerda do avatar**. Chão em y = 0. Sufixo `E` = lado esquerdo do
avatar (x positivo), `D` = lado direito (x negativo).

## 1. `Vetor3`

```swift
public struct Vetor3: Codable, Equatable, Hashable {
    public var x: Double, y: Double, z: Double
    public init(_ x: Double, _ y: Double, _ z: Double)
    public static let zero: Vetor3
    public static func + (a: Vetor3, b: Vetor3) -> Vetor3
    public static func - (a: Vetor3, b: Vetor3) -> Vetor3
    public static func * (a: Vetor3, k: Double) -> Vetor3
    public var comprimento: Double { get }
    public func distancia(ate outro: Vetor3) -> Double
}
```
Codable como array JSON `[x, y, z]`.

## 2. `Ponto` — os pontos do corpo

```swift
public enum Ponto: String, Codable, CaseIterable {
    case quadril, coluna, peito, pescoco, cabeca, topoCabeca
    case ombroE, cotoveloE, punhoE, maoE
    case ombroD, cotoveloD, punhoD, maoD
    case coxaE, joelhoE, tornozeloE, calcanharE, pontaPeE
    case coxaD, joelhoD, tornozeloD, calcanharD, pontaPeD
    public var pai: Ponto? { get }          // nil só para .quadril
    public var giratorio: Bool { get }      // tem ângulos próprios
    public var deslocamento: Vetor3 { get } // posição em relação ao pai, na postura de repouso
}
```

Pai e deslocamento na **postura de repouso** (em pé, braços caídos ao lado do
corpo, olhando para +Z). Os do lado D são iguais aos do E com x trocado de sinal.

| Ponto | pai | deslocamento | giratório |
|---|---|---|---|
| quadril | — | (0, 0, 0) (posição vem da raiz) | sim |
| coluna | quadril | (0, 0.12, 0) | sim |
| peito | coluna | (0, 0.20, 0) | sim |
| pescoco | peito | (0, 0.21, 0) | sim |
| cabeca | pescoco | (0, 0.12, 0.02) | não |
| topoCabeca | cabeca | (0, 0.15, 0) | não |
| ombroE | peito | (0.19, 0.17, 0) | sim |
| cotoveloE | ombroE | (0, -0.29, 0) | sim |
| punhoE | cotoveloE | (0, -0.26, 0) | sim |
| maoE | punhoE | (0, -0.09, 0) | não |
| coxaE | quadril | (0.09, -0.05, 0) | sim |
| joelhoE | coxaE | (0, -0.42, 0) | sim |
| tornozeloE | joelhoE | (0, -0.40, 0) | sim |
| calcanharE | tornozeloE | (0, -0.08, -0.05) | não |
| pontaPeE | tornozeloE | (0, -0.08, 0.17) | não |

Com a raiz em (0, 0.95, 0) e todos os ângulos 0, calcanhar e ponta do pé ficam
em y = 0 (no chão) e o topo da cabeça em y = 1.75.

## 3. `Angulos` e `Pose`

```swift
public struct Angulos: Codable, Equatable {
    public var flexao: Double, abducao: Double, rotacao: Double   // GRAUS
    public init(_ flexao: Double, _ abducao: Double = 0, _ rotacao: Double = 0)
    public static let zero: Angulos
}
public struct Pose: Equatable {
    public var raizPosicao: Vetor3        // padrão (0, 0.95, 0)
    public var raizRotacao: Angulos       // ângulos do próprio quadril (corpo todo)
    public var angulos: [Ponto: Angulos]  // ausente = zero. Chave .quadril é ignorada (use raizRotacao)
    public init(raizPosicao: Vetor3 = Vetor3(0, 0.95, 0), raizRotacao: Angulos = .zero, angulos: [Ponto: Angulos] = [:])
    public static let repouso: Pose
}
```
`Angulos` é Codable como array JSON `[flexao, abducao, rotacao]` (aceite também
`[flexao]` ou `[flexao, abducao]`, completando com 0).

## 4. Significado dos ângulos (o mais importante)

Cada ponto giratório gira o seu segmento e tudo o que vem depois dele na
cadeia. A rotação local é `R = R_flexao · R_abducao · R_rotacao` (aplicada a um
vetor v do filho: primeiro a rotação, depois a abdução, depois a flexão), com
os eixos do **referencial do pai**:
- **flexão** = giro em torno do eixo X (lateral);
- **abdução** = giro em torno do eixo Z (frente);
- **rotação** = giro em torno do eixo Y (comprimento do segmento em repouso).

Os SINAIS são anatômicos, definidos pelo resultado. Cada articulação escolhe
o sinal interno para que estas frases sejam verdade (partindo do repouso, só
aquele ângulo mudado):

- `raizRotacao` flexão +90: o corpo inteiro tomba para a frente, a cabeça vai
  para +Z. Flexão −90: deitado de costas, cabeça em −Z, rosto para cima (+Y).
  Abdução +: inclina para a esquerda (+X). Rotação +: vira para a esquerda (o rosto aponta para +X).
- coluna/peito/pescoco flexão +: inclina para a frente (a cabeça vai para +Z e desce).
  Abdução +: inclina para a esquerda. Rotação +: gira para a esquerda.
- ombro flexão +90: braço reto para a frente na altura do ombro; +180: braço
  reto para cima. Flexão −: braço para trás.
  Abdução +90: braço para o lado (E em +X, D em −X) na altura do ombro.
- cotovelo flexão +90 (braço caído): antebraço para a frente (+Z), punho na altura do cotovelo.
- punho flexão +: mão para a frente (+Z) quando o braço está caído.
- coxa flexão +90: coxa para a frente, joelho na altura do quadril em +Z.
  Flexão −: perna para trás. Abdução +: perna para o lado de fora (E em +X, D em −X).
  Rotação +: rotação externa (a ponta do pé gira para fora: E para +X, D para −X).
- joelho flexão +90: canela para trás (tornozelo em −Z em relação ao joelho, mesma altura).
- tornozelo flexão +: ponta do pé sobe (dorsiflexão).
- ombro rotação +: rotação externa. Com cotovelo a 90°, a mão vai para fora (E para +X, D para −X).
- Do lado D, abdução e rotação usam sinal espelhado para que "+" signifique o
  mesmo movimento anatômico nos dois lados.

## 5. `Esqueleto`

```swift
public struct Esqueleto {
    public static let padrao: Esqueleto
    public func posicoes(_ pose: Pose) -> [Ponto: Vetor3]   // posição no mundo de TODOS os Ponto.allCases
    public static let segmentos: [(Ponto, Ponto)]          // pares pai→filho para desenhar (todos os pontos com pai)
}
```
Cinemática direta: posição do filho = posição do pai + (rotação acumulada do
pai, que inclui a do próprio pai) · deslocamento do filho. A raiz começa em
`raizPosicao` com a rotação `raizRotacao`.

## 6. Testes obrigatórios

Em `EsqueletoTests.swift`, um teste para CADA frase da seção 4 e da tabela
(alturas do repouso, simetria E/D, cada sinal), mais:
- comprimento de todos os segmentos fica igual em qualquer pose (teste com
  algumas poses de ângulos variados);
- o lado D é o espelho do E (x com sinal trocado) quando os ângulos são iguais;
- `Angulos` decodifica de `[30]`, `[30, 10]` e `[30, 10, 5]`; `Vetor3` de `[1,2,3]`.

Tolerância de 0.001 m nas comparações. Rode `ferramentas/testar.sh` até tudo
passar (os testes da tarefa 001 também têm de continuar passando).

## Entrega

`tarefas/002-relatorio.md` como manda o CLAUDE.md.
