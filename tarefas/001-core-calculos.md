# Tarefa 001 — Pacote Core com os cálculos do treino

Crie o pacote Swift em `Core/` com a biblioteca `TreinoCore` e os testes.
Use EXATAMENTE os nomes e assinaturas abaixo (outro código vai depender deles).
Tudo `public`. Só `import Foundation`.

## 1. `Core/Package.swift`

- `// swift-tools-version: 5.9`
- nome `TreinoCore`, plataformas `.iOS(.v17)` e `.macOS(.v14)`
- produto library `TreinoCore`, alvo `TreinoCore` (em `Sources/TreinoCore`)
- alvo de teste `TreinoCoreTests` (em `Tests/TreinoCoreTests`)

## 2. Estimativa de 1RM — `Sources/TreinoCore/UmRM.swift`

```swift
public enum FormulaUmRM: String, Codable, CaseIterable { case epley, brzycki }
public func estimarUmRM(peso: Double, repeticoes: Int, formula: FormulaUmRM = .epley) -> Double?
```
- `peso <= 0` ou `repeticoes <= 0` ou `repeticoes > 12` → `nil` (estimativa não confiável).
- `repeticoes == 1` → devolve o próprio `peso` (nas duas fórmulas).
- Epley: `peso * (1 + repeticoes / 30)`. Brzycki: `peso * 36 / (37 - repeticoes)`.

## 3. Calculadora de anilhas — `Sources/TreinoCore/Anilhas.swift`

```swift
public struct ResultadoAnilhas: Equatable {
    public let porLado: [Double]      // anilhas de UM lado, da maior para a menor
    public let pesoAlcancado: Double  // barra + 2 * soma(porLado)
    public let exato: Bool            // |pesoAlcancado - pesoPedido| < 0.001
}
public struct CalculadoraDeAnilhas {
    public let pesoBarra: Double
    public let anilhasDisponiveis: [Double]
    public init(pesoBarra: Double = 20, anilhasDisponiveis: [Double] = [25, 20, 15, 10, 5, 2.5, 1.25])
    public func calcular(pesoTotal: Double) -> ResultadoAnilhas
}
```
- Quantidade ilimitada de cada anilha. Escolha sempre a maior anilha que cabe
  (guloso). O resultado nunca passa do pedido: fica igual ou abaixo, o mais perto possível.
- `pesoTotal <= pesoBarra` → `porLado = []`, `pesoAlcancado = pesoBarra`,
  `exato` = (pesoTotal == pesoBarra).
- Ex.: 100 kg com barra 20 → `[25, 15]`, 100, exato. 101 kg → `[25, 15]`, 100, não exato.

## 4. Cronômetro de descanso — `Sources/TreinoCore/CronometroDescanso.swift`

Sem `Timer`: o tempo atual é sempre passado como parâmetro (para dar para testar).

```swift
public enum EstadoCronometro: Equatable { case parado, rodando, pausado }
public struct CronometroDescanso: Equatable {
    public private(set) var duracao: TimeInterval
    public private(set) var estado: EstadoCronometro
    public init(duracao: TimeInterval)
    public mutating func iniciar(em agora: Date)
    public mutating func pausar(em agora: Date)
    public mutating func retomar(em agora: Date)
    public mutating func ajustar(segundos: TimeInterval, em agora: Date)
    public mutating func pular()
    public func restante(em agora: Date) -> TimeInterval
    public func terminou(em agora: Date) -> Bool
    public func horarioDoFim() -> Date?
}
```
Regras:
- Novo: `estado == .parado`, `restante` = `duracao`.
- `iniciar` (de qualquer estado): começa do zero, conta `duracao` a partir de `agora`, estado `.rodando`.
- `restante` nunca é negativo (mínimo 0). Rodando: tempo que falta até o fim.
  Pausado: o que faltava no momento da pausa (congela).
- `pausar` só tem efeito se `.rodando`; `retomar` só se `.pausado` (continua de onde parou).
- `ajustar(segundos:em:)` soma (ou subtrai, se negativo) ao tempo que falta,
  em qualquer estado; o restante nunca fica abaixo de 0. Também muda `duracao` na mesma quantidade (mínimo 0).
- `pular()`: estado `.parado` e `restante` passa a ser 0 até o próximo `iniciar`.
- `terminou` = estado `.rodando` e `restante == 0`.
- `horarioDoFim()` = data em que chega a 0 se `.rodando`; `nil` nos outros estados
  (o app usa isso para agendar a notificação).

## 5. Modelos do treino — `Sources/TreinoCore/Modelos.swift`

```swift
public enum TipoDeSerie: String, Codable, CaseIterable { case aquecimento, normal, falha, dropset }
public struct SerieRegistrada: Codable, Equatable, Identifiable {
    public var id: UUID
    public var tipo: TipoDeSerie
    public var peso: Double          // kg
    public var repeticoes: Int
    public var rpe: Double?          // 6...10, opcional
    public var concluida: Bool
    public init(id: UUID = UUID(), tipo: TipoDeSerie = .normal, peso: Double, repeticoes: Int, rpe: Double? = nil, concluida: Bool = false)
    public var volume: Double { get }   // peso * repeticoes
}
public struct ExercicioNoTreino: Codable, Equatable, Identifiable {
    public var id: UUID
    public var exercicioID: String       // ex.: "agachamento-livre"
    public var series: [SerieRegistrada]
    public var descansoSegundos: Int     // padrão 90
    public var observacao: String
    public init(id: UUID = UUID(), exercicioID: String, series: [SerieRegistrada] = [], descansoSegundos: Int = 90, observacao: String = "")
}
public struct Treino: Codable, Equatable, Identifiable {
    public var id: UUID
    public var nome: String
    public var inicio: Date
    public var fim: Date?
    public var exercicios: [ExercicioNoTreino]
    public init(id: UUID = UUID(), nome: String, inicio: Date, fim: Date? = nil, exercicios: [ExercicioNoTreino] = [])
    public var volumeTotal: Double { get }     // soma do volume das séries CONCLUÍDAS que não são aquecimento
    public var seriesConcluidas: Int { get }   // conta séries concluídas que não são aquecimento
    public var duracao: TimeInterval? { get }  // fim - inicio, nil se não terminou
}
```

## 6. Recordes — `Sources/TreinoCore/Recordes.swift`

```swift
public struct Recordes: Equatable {
    public var maiorPeso: Double?      // maior peso numa série válida
    public var melhorUmRM: Double?     // maior 1RM estimado (Epley) numa série válida
    public var maiorVolumeSerie: Double?
    public init(maiorPeso: Double? = nil, melhorUmRM: Double? = nil, maiorVolumeSerie: Double? = nil)
}
public func calcularRecordes(exercicioID: String, treinos: [Treino]) -> Recordes
```
- Série válida = concluída, não aquecimento, `peso > 0`, `repeticoes > 0`, do exercício pedido.
- Sem nenhuma série válida → todos `nil`.
- `melhorUmRM` ignora séries em que `estimarUmRM` dá `nil` (ex.: mais de 12 reps).

## 7. Testes

Escreva testes XCTest cobrindo todas as regras acima, incluindo os casos-limite
(0 reps, 13 reps, peso abaixo da barra, pausar/retomar, ajustar abaixo de zero,
pular, aquecimento fora do volume, codificar e decodificar um `Treino` em JSON
e conferir que volta igual). Rode `ferramentas/testar.sh` até tudo passar.

## Entrega

`tarefas/001-relatorio.md` como manda o CLAUDE.md.
