# Relatório da tarefa 020 — Catálogo completo, parte 2

## O que foi feito

Criei os **47 exercícios** da parte 2 em `Dados/exercicios/`, um arquivo por
Write, no formato de `rosca-martelo.json`: pernas (14), glúteos (8),
panturrilhas (4), abdômen (11) e cardio/corpo inteiro (10). O catálogo foi de
161 para **208 arquivos**.

Nenhum dos exercícios da parte 2 existia: conferi os 47 ids um por um contra
`Dados/exercicios/` antes de começar. Os 161 anteriores não foram alterados.

O primeiro músculo primário decide o cartão no app, então ficou assim:
`quadriceps`/`posteriores`/`adutores`/`abdutores` → Pernas, `gluteos` → Glúteos,
`panturrilhas` → Panturrilhas, `abdomen`/`obliquos` → Abdômen. Os 10 de
cardio/corpo inteiro entraram em `GrupoDoApp.idsDeCorpoInteiro` e por isso saem
dos outros cartões. `"tipo": "tempo"` ficou em 11 arquivos: `cadeirinha-isometrica`,
`hollow-hold` e os 9 cardio (a esteira, o remo, a bicicleta, o elíptico, a escada,
a corda e o trenó).

## Arquivos criados

- Pernas: `leg-press-horizontal`, `leg-press-unilateral`, `agachamento-halteres`,
  `agachamento-pendulo`, `agachamento-sissy`, `agachamento-pistol`,
  `agachamento-lateral`, `afundo-smith`, `extensora-unilateral`,
  `flexora-unilateral`, `stiff-halteres`, `nordic-curl`, `cadeirinha-isometrica`,
  `salto-caixote`
- Glúteos: `hip-thrust-maquina`, `hip-thrust-unilateral`, `gluteo-maquina`,
  `abducao-polia`, `caminhada-lateral-elastico`, `abducao-elastico`,
  `extensao-quadril-banco`, `frog-pump`
- Panturrilhas: `panturrilha-smith`, `panturrilha-burrinho`, `panturrilha-hack`,
  `tibial-anterior`
- Abdômen: `abdominal-maquina`, `flexao-lateral-halter`, `elevacao-pernas-deitado`,
  `elevacao-joelhos-paralela`, `abdominal-canivete`, `hollow-hold`,
  `prancha-toque-ombro`, `pallof-press`, `lenhador-polia`, `abdominal-declinado`,
  `abdominal-remador`
- Cardio e corpo inteiro: `pular-corda`, `remo-ergometro`,
  `bicicleta-ergometrica`, `esteira`, `eliptico`, `escada`, `thruster`,
  `power-clean`, `wall-ball`, `empurrar-treno`

## Core alterado

- `Core/Sources/TreinoCore/Catalogo/GrupoDoApp.swift` — `idsDeCorpoInteiro` de 5
  para **15** ids (os 5 antigos + os 10 novos). Comentários ajustados.
- `Core/Tests/TreinoCoreTests/GrupoDoAppTests.swift` — `testCorpoInteiroNaoTemGrupoMuscular`
  passou a exigir 15 ids, `testContagemPorGrupoSomaOCatalogoInteiro` passou a
  exigir 15 no cartão, e `testOsCincoCardioFicamNoCorpoInteiro` virou
  `testOsCardioFicamNoCorpoInteiro`. **Nada foi enfraquecido**: os números
  ficaram mais apertados, e os testes continuam checando que todo exercício cai
  em um cartão, que a soma dos cartões fecha com o catálogo e que cada exercício
  do cartão tem um músculo do cartão.

## Conflito entre a tarefa e os testes

A tarefa pede **4–6 passos** em `execucao`, mas
`CatalogoCompletoTests.testTextosPreenchidosDentroDosLimites` exige **3 a 5**.
Usei **4 passos** em todos os 47 arquivos, o que satisfaz os dois. Não mexi
nesse teste.

## Testes

`ferramentas/testar.sh` — tudo passando:

```
Executed 276 tests, with 0 failures (0 unexpected) in 1.865 (1.865) seconds
```

`CatalogoCompletoTests` (9 testes) e `GrupoDoAppTests` (7 testes) passaram, então
os 47 arquivos decodificam, os ids e os nomes são únicos e cada exercício cai no
cartão certo. Os mínimos por grupo muscular já eram atendidos pelos 161 arquivos
anteriores, então nada deles foi forçado.

## Dúvidas e o que ficou faltando

- **`ferramentas/acentuar.py` não rodou**: o comando foi negado por falta de
  aprovação (uma vez nesta tarefa, igual ao que aconteceu na 019; não insisti).
  Conferi os acentos à mão com busca no Grep — por palavras sem acento que
  precisariam de um e por caracteres fora do latim. Nenhuma falta. **O `--gravar`
  não foi usado**, então a conferência é por busca textual, não pela ferramenta.
- **Equipamento do `pular-corda` e do `wall-ball` ficou `pesoCorporal`**: a lista
  permitida não tem "corda" nem "bola", e o campo não pode ficar vazio. Se quiser,
  dá para criar um equipamento novo no enum.
- **`tibial-anterior` usa `panturrilhas` como primário**: o tibial anterior não
  existe na lista de músculos permitida, e o exercício precisa de um primário
  conhecido para cair num cartão. O texto explica que trabalha a frente da canela.
- **`salto-caixote` e `eliptico`/`remo`/`bicicleta`/`escada` usam `maquina`** onde
  o item real é um caixote ou uma máquina de cardio; é a aproximação mais próxima
  da lista permitida.
- Os 47 exercícios novos **não têm `animacao`** (campo opcional; só os 8 do lote
  inicial têm). Cobrir o catálogo inteiro com avatar é trabalho separado.
- Os tempos dos cardio estão em segundos (`"60–180 s"`), porque o teste exige que
  `repeticoes` de `tipo: tempo` termine em "s". Fica menos legível que "2–3 min".