# Tarefa 006 — Treino ao vivo, descanso automático e histórico

Depende das tarefas 001–005. É a tela que o usuário mais usa na academia:
tem de ser rápida, com botões grandes e sem travar.

## 1. Core: sessão de treino — `Core/Sources/TreinoCore/Sessao/`

```swift
public struct SessaoDeTreino: Equatable {
    public private(set) var treino: Treino
    public private(set) var descanso: CronometroDescanso
    public private(set) var exercicioDoDescanso: UUID?     // ExercicioNoTreino.id
    public init(nome: String, inicio: Date)
    public init(rotina: Rotina, inicio: Date, historico: [Treino])   // ver Rotina abaixo
    public mutating func adicionarExercicio(_ exercicioID: String, descansoSegundos: Int = 90)
    public mutating func removerExercicio(id: UUID)
    public mutating func moverExercicio(de origem: IndexSet, para destino: Int)
    public mutating func adicionarSerie(exercicio: UUID)    // copia peso/reps da última série desse exercício (ou 0/0)
    public mutating func removerSerie(exercicio: UUID, serie: UUID)
    public mutating func atualizarSerie(exercicio: UUID, serie: SerieRegistrada)
    public mutating func concluirSerie(exercicio: UUID, serie: UUID, em agora: Date)  // marca concluída e INICIA o descanso daquele exercício (não inicia se for a última série do último exercício)
    public mutating func desmarcarSerie(exercicio: UUID, serie: UUID)
    public mutating func ajustarDescanso(segundos: TimeInterval, em agora: Date)
    public mutating func pularDescanso()
    public mutating func finalizar(em agora: Date) -> Treino  // remove séries vazias (peso 0 e reps 0 não concluídas) e exercícios sem série; grava fim
}
```

## 2. Core: rotinas (modelos de treino)

```swift
public struct ExercicioDaRotina: Codable, Equatable, Identifiable {
    public var id: UUID
    public var exercicioID: String
    public var series: Int            // quantas séries
    public var repeticoesAlvo: ClosedRange<Int>?   // ex.: 8...12
    public var descansoSegundos: Int
    public var grupoSuperserie: Int?  // exercícios com o mesmo número formam superset
}
public struct Rotina: Codable, Equatable, Identifiable {
    public var id: UUID
    public var nome: String
    public var exercicios: [ExercicioDaRotina]
}
```
`SessaoDeTreino(rotina:inicio:historico:)` cria as séries já preenchidas com o
peso e as repetições da última vez que o usuário fez aquele exercício
(procura no `historico`, o treino mais recente primeiro; sem histórico = 0).
Em superset, o descanso só começa depois da série do ÚLTIMO exercício do grupo.

## 3. Core: armazenamento — `Core/Sources/TreinoCore/Armazenamento.swift`

```swift
public final class Armazenamento {
    public init(pasta: URL)
    public func carregarTreinos() throws -> [Treino]       // mais recente primeiro
    public func salvar(treino: Treino) throws
    public func apagar(treinoID: UUID) throws
    public func carregarRotinas() throws -> [Rotina]
    public func salvar(rotinas: [Rotina]) throws
    public func carregarSessaoEmAndamento() throws -> Treino?   // para não perder o treino se o app fechar
    public func salvar(sessaoEmAndamento: Treino?) throws
}
```
JSON (datas ISO 8601), gravação atômica (`.atomic`). Um arquivo por treino em
`treinos/<id>.json`; `rotinas.json`; `sessao.json`.

## 4. App

- Aba **Treinar**: "Começar treino vazio", lista de rotinas (criar, editar,
  apagar, duplicar), e se existe sessão em andamento, um cartão "Continuar treino".
- Tela do treino: cabeçalho com nome, tempo decorrido, volume e séries; para
  cada exercício um cartão com o nome (toque abre o detalhe com o avatar),
  as séries em linhas (Série, Anterior, kg, Reps, ✓), campos numéricos com
  teclado decimal, botão "+ Série". Tocar ✓ conclui e liga o descanso.
  "Anterior" mostra o que fez da última vez naquela série.
- Barra de descanso fixa embaixo quando o descanso está rodando: tempo
  grande, −15 s, +15 s, Pular, e barra de progresso.
- Notificação local quando o descanso acaba (agendada pelo
  `horarioDoFim()`, cancelada se pular/ajustar), com som. Pedir permissão na
  primeira vez que um descanso começar.
- Vibração leve (`UIImpactFeedbackGenerator`) ao concluir série e ao fim do descanso.
- Botão Finalizar → resumo (duração, volume, séries, recordes batidos no dia
  comparando com `calcularRecordes` do histórico antes deste treino) → salva.
- Aba **Histórico**: lista dos treinos (data, nome, duração, volume), detalhe
  com as séries, apagar com deslizar.
- A sessão em andamento é salva a cada mudança (`salvar(sessaoEmAndamento:)`).

## 5. Testes

`SessaoTests.swift`, `RotinaTests.swift`, `ArmazenamentoTests.swift`
(pasta temporária): cada regra acima, inclusive superset, "anterior" vindo do
histórico, finalizar limpando vazios, e ida e volta em JSON.

## Entrega

`tarefas/006-relatorio.md`.
