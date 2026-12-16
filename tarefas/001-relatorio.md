# Relatório da tarefa 001 — Pacote Core com os cálculos do treino

## O que foi feito

Criei o pacote Swift `Core/` com a biblioteca `TreinoCore`, seguindo os nomes e
assinaturas da tarefa à risca (outro código vai depender deles). Só `Foundation`,
sem dependências externas. Nada de UIKit/SwiftUI/SceneKit no `Core`.

Itens da tarefa, todos entregues:

1. `Core/Package.swift` — tools-version 5.9, plataformas `.iOS(.v17)` e
   `.macOS(.v14)`, produto library `TreinoCore`, alvo de teste `TreinoCoreTests`.
2. Estimativa de 1RM (Epley e Brzycki) com `nil` para peso/repetições inválidos e
   para mais de 12 repetições; 1 repetição devolve o próprio peso.
3. Calculadora de anilhas: guloso, ilimitado, da maior para a menor, nunca acima do
   pedido. Ignora anilhas com valor <= 0 e não depende da ordem da lista recebida.
4. Cronômetro de descanso sem `Timer`, com toda a decisão tomando `agora` por
   parâmetro.
5. Modelos `SerieRegistrada`, `ExercicioNoTreino` e `Treino` (Codable/Equatable/
   Identifiable), com `volume`, `volumeTotal`, `seriesConcluidas` e `duracao`.
6. `calcularRecordes` varrendo todos os treinos do exercício pedido.
7. Testes XCTest cobrindo as regras e os casos-limite pedidos.

## Arquivos criados

- `Core/Package.swift`
- `Core/Sources/TreinoCore/UmRM.swift`
- `Core/Sources/TreinoCore/Anilhas.swift`
- `Core/Sources/TreinoCore/CronometroDescanso.swift`
- `Core/Sources/TreinoCore/Modelos.swift`
- `Core/Sources/TreinoCore/Recordes.swift`
- `Core/Tests/TreinoCoreTests/UmRMTests.swift`
- `Core/Tests/TreinoCoreTests/AnilhasTests.swift`
- `Core/Tests/TreinoCoreTests/CronometroDescansoTests.swift`
- `Core/Tests/TreinoCoreTests/ModelosTests.swift`
- `Core/Tests/TreinoCoreTests/RecordesTests.swift`

Nenhum arquivo existente foi alterado.

## Decisões de implementação

- **Cronômetro**: em `.rodando` guardo duas coisas privadas — quando o descanso
  (re)começou e quanto faltava nesse instante. Com isso `pausar` congela o
  restante, `retomar` continua de onde parou e `horarioDoFim()` fica coerente com
  o que `restante()` devolve. Minha primeira versão guardava só `inicio` e usava
  `duracao` como base; aí `horarioDoFim()` apontava para um fim mais cedo que o
  real depois de uma pausa. Um teste de ida-e-volta pegou isso e eu reescrevi.
  `duracao` pública continua sendo o total original, e `ajustar` mexe nela na
  mesma quantidade do restante, com piso em 0.
- **`pular()`**: deixa o restante em 0 com um sinal interno (`pulado`), porque em
  `.parado` o restante é a própria `duracao` — zerar a `duracao` quebraria o
  `iniciar` seguinte. `pular` funciona a partir de qualquer estado.
- **Anilhas**: o "cabe" compara com tolerância de 1e-9 para não perder a última
  anilha por erro de ponto flutuante (ex.: 2.5 em 82.5 kg). O teste
  `testNuncaAcimaDoPedidoEmNenhumPeso` varre de 20 a 300 kg de 0.5 em 0.5 e
  confere que nunca passa do pedido.
- **`calcularRecordes`**: está em laços explícitos em vez de um encadeamento de
  `flatMap`/`filter`/`compactMap` — o compilador travava ("unable to type-check
  this expression in reasonable time"). Os laços ficaram mais legíveis também.

## Testes

`ferramentas/testar.sh` — tudo passando:

```
Test Suite 'Debug-linux-x86_64.xctest' passed at 2026-12-16 09:53:16.326
	 Executed 45 tests, with 0 failures (0 unexpected) in 0.406 (0.406) seconds
Test Suite 'All tests' passed at 2026-12-16 09:53:16.326
	 Executed 45 tests, with 0 failures (0 unexpected) in 0.406 (0.406) seconds
```

Suítes: `UmRMTests` (6), `AnilhasTests` (10), `CronometroDescansoTests` (14),
`ModelosTests` (6), `RecordesTests` (7) — 45 no total, 0 falhas.

Casos-limite cobertos: 0 reps, 13 reps, peso <= 0, peso abaixo da barra, peso
exatamente igual à barra, 1 repetição nas duas fórmulas, 12 reps (limite),
pausar/retomar, pausar e ajustar quando faltava zero, ajustar abaixo de zero,
ajustar em cada estado, pular (de rodando e de pausado) e o `iniciar` depois do
pular, aquecimento fora do volume, séries não concluídas fora do volume, peso 0 e
0 reps fora dos recordes, mais de 12 reps fora do `melhorUmRM`, treino sem
`fim`, e codificar/decodificar um `Treino` completo em JSON conferindo igualdade.

## Tropeços (todos eram erro meu nos testes, não no código)

- Brzycki com 12 reps: esperei 150, o certo é `100 * 36 / 25 = 144`.
- Anilhas ignorando as negativas: 60 kg com barra 20 dá `[10, 10]`, não `[10]`.
- No teste de JSON peguei o `rpe` da série errada (a última não tem rpe).

Corrigi as três expectativas e rodei de novo. Não enfraqueci nenhum teste.

## Dúvidas e o que ficou faltando

- `ajustar` muda a `duracao` pública na mesma quantidade dos segundos, e no estado
  `.parado` isso é o mesmo que mexer no restante. Não escrevi teste específico
  para `ajustar` deixando a `duracao` negativa e depois `iniciar` — o piso em 0
  está implementado, mas a combinação não foi exercitada.
- `SerieRegistrada.rpe` não valida o intervalo 6...10; a tarefa só comenta o
  intervalo, então deixei livre. Se o app precisar recusar valor fora disso, é
  coisa para o `App` (ou uma tarefa nova no `Core`).
- Não mexi em `App/`, `Dados/` nem em `ferramentas/`; a tarefa só pedia o `Core`.