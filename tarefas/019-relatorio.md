# Relatório da tarefa 019 — Catálogo completo, parte 1

## O que foi feito

Criei os **49 exercícios** da parte 1 em `Dados/exercicios/`, um arquivo por
Write, no formato de `rosca-martelo.json`: peito (10), costas (10), ombros (10),
bíceps (8), tríceps (8) e antebraço/trapézio (3). O catálogo foi de 112 para
**161 arquivos**.

O primeiro músculo primário ficou no grupo do exercício da tarefa (peito, costas,
ombros, bíceps, tríceps, antebraço, trapézio), porque é o que decide o cartão no
app. `suspensao-barra` é o único com `"tipo": "tempo"`.

## O que já estava pronto (e o que não estava)

O commit `ca604b0` se chama "Tarefas 019 e 020: catálogo completo", mas ele só
adicionou os dois arquivos `.md` das tarefas. **Nenhum exercício da 019 (nem da
020) existia.** Conferi id por id contra `Dados/exercicios/` e fiz a parte 1 do
zero. Os 112 arquivos que já existiam não foram alterados.

## Arquivos criados

49 arquivos novos em `Dados/exercicios/`, nenhum existente alterado:

- Peito: `supino-reto-halteres`, `supino-declinado-halteres`, `supino-maquina`,
  `supino-inclinado-maquina`, `supino-reto-smith`, `supino-inclinado-smith`,
  `crucifixo-inclinado-halteres`, `crossover-polia-media`, `pullover-halter`,
  `flexao-joelhos`
- Costas: `remada-curvada-supinada`, `remada-pendlay`, `remada-apoiada-banco`,
  `remada-baixa-unilateral`, `remada-invertida`, `puxada-maquina`,
  `puxada-triangulo`, `barra-fixa-assistida`, `pulldown-unilateral`, `rack-pull`
- Ombros: `elevacao-lateral-maquina`, `desenvolvimento-smith`,
  `elevacao-frontal-polia`, `elevacao-frontal-barra`, `crucifixo-inverso-polia`,
  `elevacao-lateral-inclinada`, `remada-alta-barra`, `remada-alta-polia`,
  `landmine-press`, `desenvolvimento-kettlebell`
- Bíceps: `rosca-barra-w`, `rosca-spider`, `rosca-scott-halter`,
  `rosca-scott-maquina`, `rosca-martelo-corda`, `rosca-zottman`, `rosca-drag`,
  `rosca-polia-unilateral`
- Tríceps: `triceps-testa-halteres`, `triceps-frances-barra`,
  `triceps-polia-acima-cabeca`, `triceps-polia-barra-v`, `triceps-maquina`,
  `paralelas-maquina`, `flexao-diamante`, `triceps-polia-inverso`
- Antebraço/trapézio: `rolo-de-punho`, `suspensao-barra`, `encolhimento-polia`

## Conflito entre a tarefa e os testes

A tarefa pede **4–6 passos** em `execucao`, mas
`CatalogoCompletoTests.testTextosPreenchidosDentroDosLimites` exige **3 a 5**.
Usei **4 a 5 passos**, o que satisfaz os dois. Não mexi no teste.

## Testes

`ferramentas/testar.sh` — tudo passando:

```
Executed 276 tests, with 0 failures (0 unexpected) in 0.996 (0.996) seconds
```

Os 10 testes de `CatalogoCompletoTests` passaram (decodificação, ids únicos,
nomes únicos, limites de texto, séries 3–4, repetições realistas), assim como os
de `GrupoDoAppTests`. Os mínimos por grupo muscular já eram atendidos pelos
112 arquivos anteriores, então nada deles foi forçado.

## Dúvidas e o que ficou faltando

- **`ferramentas/acentuar.py` não rodou**: o comando `python3
  ferramentas/acentuar.py` foi negado por falta de aprovação (duas vezes, então
  mudei de abordagem). Em vez disso conferi os acentos à mão com busca no Grep por
  palavras que pedem acento; não encontrei nenhuma faltando. **Não foi possível
  usar o `--gravar`**, então a conferia é por busca textual, não pela ferramenta.
- Enquanto escrevia, digitei 7 erros de digitação em textos (`raspbar`,
  `juntandoindo`, dois `bringing`, `cargar`, `Ajeite`, `Otimo`). Todos foram
  corrigidos antes dos testes e os arquivos estão limpos.
- Os exercícios novos **não têm `animacao`** (o campo é opcional e só os 8 do
  lote inicial têm). Se o avatar precisa cobrir o catálogo inteiro, isso é
  trabalho separado.
- **A tarefa 020 (parte 2) não foi feita** — está fora deste arquivo.