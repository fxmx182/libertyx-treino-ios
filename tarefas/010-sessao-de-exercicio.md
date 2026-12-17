# Tarefa 010 — Novo rumo: séries, descanso e "exercício realizado" (Core)

O dono do app mudou o rumo. O app é um **auxiliar de treino simples e
funcional**: a pessoa escolhe o exercício, faz as séries tocando num botão a
cada série, o app conta o **descanso (padrão 60 s)** entre uma série e outra,
e ao terminar a última série mostra **"Exercício realizado"**. O avatar sai do
app por enquanto (a tarefa 011 cuida do App). Esta tarefa é só o `Core`.

## 1. Exercício sem animação
`Exercicio.animacao` vira opcional (`Animacao?`). Os exercícios novos não
terão animação. Ajuste o que quebrar (testes do avatar podem usar `!` ou
`guard let`). Acrescente ao `Exercicio` (opcionais no JSON, com padrão):
- `seriesPadrao: Int` (padrão 3 se faltar no JSON)
- `repeticoes: String` (ex.: `"8–12"`; padrão `"10–12"`)
- `tipo: TipoDeExercicio` = `.forca` (padrão) | `.tempo` (prancha, etc.:
  a "repetição" é em segundos) — `repeticoes` aí é ex. `"30–45 s"`.
Use `init(from decoder:)` com `decodeIfPresent` para os padrões.

## 2. `Treino/SessaoDeExercicio.swift` — a máquina de estados
```swift
public struct SessaoDeExercicio: Codable, Equatable {
    public enum Fase: Codable, Equatable { case emSerie, descansando, realizado }
    public let exercicioID: String
    public private(set) var totalDeSeries: Int
    public private(set) var series: [SerieFeita]   // só as concluídas
    public private(set) var fase: Fase
    public private(set) var descansoPadrao: TimeInterval
    public private(set) var fimDoDescanso: Date?    // nil fora do descanso
    public private(set) var inicio: Date?           // 1ª série concluída - ou toque em começar
    public private(set) var fim: Date?
}
public struct SerieFeita: Codable, Equatable { numero, repeticoes: Int?, peso: Double?, horario: Date }
```
Regras (tudo recebe `em agora: Date`, nada de `Date()` dentro do Core):
- `init(exercicioID:totalDeSeries:descanso:)` → fase `.emSerie`, série atual 1.
- `serieAtual: Int` (1-based; = series.count + 1 enquanto não realizado).
- `concluirSerie(repeticoes:peso:em:)`: grava a série; se ainda faltam
  séries → `.descansando` com `fimDoDescanso = agora + descansoPadrao`; se era
  a última → `.realizado`, `fim = agora` (sem descanso depois da última).
- `restanteDoDescanso(em:) -> TimeInterval` (0 se não está descansando).
- `atualizar(em:)`: se `.descansando` e o tempo acabou → volta a `.emSerie`.
  (O App chama a cada tique; o tempo vem do relógio, então funciona mesmo se o
  app ficou em segundo plano.)
- `pularDescanso(em:)` → `.emSerie` já.
- `ajustarDescanso(segundos:em:)`: soma/subtrai no descanso EM CURSO
  (nunca abaixo de 0; se chegar a 0, vai para `.emSerie`).
- `mudarTotalDeSeries(_:)`: entre `max(1, series.count)` e 20; se diminuir
  até `series.count` durante o descanso → `.realizado`.
- `desfazerUltimaSerie(em:)`: tira a última; volta para `.emSerie` (até de
  `.realizado`, limpando `fim`).
- `resumo -> ResumoDoExercicio`: séries feitas, repetições somadas, volume
  (peso × reps, só onde houver os dois), duração (`fim - inicio`).
`Treino/CronometroDescanso.swift` (o antigo) pode ficar; não precisa usar.

## 3. Histórico e preferências
- `Treino/RegistroDeExercicio.swift`: `RegistroDeExercicio: Codable, Identifiable`
  (id, exercicioID, nomeDoExercicio, data, series: [SerieFeita], duracao).
  `init(sessao:nome:)` a partir de uma sessão `.realizado`.
- `Treino/Historico.swift`: `struct Historico: Codable` com `registros`,
  `adicionar(_:)`, `porDia(calendario:) -> [(dia: Date, registros: [...])]`
  (mais novo primeiro), `feitosNoDia(_:calendario:)`, `diasSeguidos(ate:calendario:)`
  (sequência de dias com pelo menos 1 registro, contando hoje ou ontem como
  ponta), `ultimoRegistro(de exercicioID:)` (para sugerir peso/reps).
  `codificar() -> Data` e `static func decodificar(_ Data) throws`.
- `Treino/Preferencias.swift`: `PreferenciasDeTreino: Codable` com
  `descansoPadrao = 60`, `seriesPadrao: Int? = nil` (nil = usa o do exercício),
  `som = true`, `vibracao = true`; descanso limitado a 15...300.

## 4. Testes (arquivos pequenos, um por assunto)
Cobrir: fluxo completo 3 séries (emSerie → descansando → emSerie ... →
realizado sem descanso no fim), descanso termina pelo relógio em `atualizar`,
pular, ajustar (+15, −15, até zerar), mudar total para cima/baixo (inclusive
encerrar), desfazer (inclusive de realizado), resumo (volume só com peso e
reps), histórico por dia / dias seguidos (com `Calendar(identifier: .gregorian)`
e fuso fixo), JSON ida e volta, exercício antigo e novo decodificando com os
padrões.

`ferramentas/testar.sh` passando. Não mexa em `App/` nem em `Dados/`.
Entrega: `tarefas/010-relatorio.md`.
