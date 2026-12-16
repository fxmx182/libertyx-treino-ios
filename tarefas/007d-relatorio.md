# Tarefa 007d — relatório

## O que fiz

1. `ferramentas/avatar/buscar_pesos.py` (novo): bisseção do peso de cada alvo, com
   rig temporário → escala → medida pelas cabeças dos ossos (como na 007c). A busca
   **repete rodadas** (até 5): arrumar uma medida mexe nas outras, porque o rig
   reposiciona as juntas ao reencaixar a malha.
2. `ferramentas/avatar/medidas_humanos.py` (novo): alvos, medida e helper `mede`.
   `util_humanos.py` ganhou `CORPOS`/`macro_de` (vieram do `gerar_humanos.py`) e
   `limites_com_alvos` (malha com os shape keys aplicados).
3. `gerar_humanos.py`: aplica os alvos logo depois de `create_human`, **antes** do
   rig e das roupas, com os pesos fixados num dicionário por sexo.
4. Gerei os dois `.blend`, renderizei e olhei; rodei `medir_proporcoes.py` nos dois
   e `ferramentas/testar.sh`.

## Pesos achados (ferramentas/avatar/gerar_humanos.py)

| corpo | coxa→joelho | joelho→tornozelo | ombro→cotovelo | cotovelo→punho |
|---|---|---|---|---|
| mulher | `incr` 0,193 | `decr` 0,082 | `incr` 0,562 | `incr` 0,508 |
| homem  | `decr` 0,125 | `decr` 0,779 | `incr` 0,438 | `decr` 0,300 |

Nenhum peso bateu em 1 sem chegar. A tolerância da busca está em ±0,001 m (a tarefa
pede ±0,015; apertei para caber no teste, e todos os 8 valores cabem).

## Medidas antes/depois (metros, corpo de 1,75 m)

| medida | alvo | mulher antes | mulher depois | homem antes | homem depois |
|---|---|---|---|---|---|
| coxa→joelho | 0,42 | 0,3845 | **0,4200** | 0,4313 | **0,4200** |
| joelho→tornozelo | 0,40 | 0,3916 | **0,4004** | 0,4493 | **0,4006** |
| ombro→cotovelo | 0,29 | 0,2399 | **0,2903** | 0,2598 | **0,2900** |
| cotovelo→punho | 0,26 | 0,2178 | **0,2602** | 0,2754 | **0,2604** |

"Antes" = o que estava em `Dados/avatar/` (007c); "depois" = os JSON novos.
Maior erro: 0,0006 m.

## Aparência (olhei as duas prévias)

Os dois continuam com cara de gente normal, sem braço de gorila: o braço fica
proporcional ao tronco e a mão chega mais ou menos na metade da coxa, que é o normal
para 1,75 m. A mulher ficou com o braço bem mais longo que antes (0,24 → 0,29 de
húmero), o que muda a silhueta: o braço agora desce mais e as mãos param na coxa em
vez de acima dela. As pernas ficaram com o comprimento clássico (0,42 + 0,40). O
homem perdeu a canela longa (0,45 → 0,40) e o braço ficou um pouco mais curto.
Roupas e sapatos continuam ajustados (foram carregados depois dos alvos). Nada
estranho no rosto, pescoço ou ombros.

## Arquivos

- novos: `ferramentas/avatar/buscar_pesos.py`, `ferramentas/avatar/medidas_humanos.py`
- alterados: `ferramentas/avatar/gerar_humanos.py`, `ferramentas/avatar/util_humanos.py`
- regenerados: `.cache-avatar/humano-{mulher,homem}.blend`, `previas/avatar/*.png`,
  `Dados/avatar/proporcoes-{mulher,homem}.json`
- **fora de `ferramentas/avatar/`**: `Core/Tests/TreinoCoreTests/ProporcoesTests.swift`
  e os dois JSON acima. O teste guardava os números antigos (0,2399 / 0,2598) e
  afirmava que o braço era *mais curto* que o do Core — as duas coisas são
  justamente o que a 007d muda. Troquei por uma checagem das 4 medidas nos dois
  corpos contra os valores do Core, com ±0,001 (mais estrita que antes, que olhava
  um número só). Não enfraqueci o teste.

## Duvida importante: a escala ignorava os alvos

`ajustar_rig` media a altura pela malha BASE, que não conhece os shape keys. Com os
alvos ligados, o corpo não media 1,75 m (1,7167 a mulher, 1,7524 o homem) e o pé
subia do chão: o sapato do homem foi parar em z = 0,07 e `medir_proporcoes.py`
**quebrou** ("nenhum vertice de Human.shoes02 abaixo de z=0.06"). Arrumei usando a
malha com os alvos para escalar e por no chão (`limites_com_alvos`), e a busca
passou a usar a mesma escala. Agora os dois corpos ficam exatamente 1,75 m com o pé
no chão, e as medidas são tiradas nessa escala — que é o que a tarefa assume.

Consequência: os números "antes" acima saíram da escala 1,0327 (base) e os "depois"
da 1,0696 (mulher) / 1,0285 (homem). Se algo mais depender dessa escala (animações,
quadros), vale conferir.

## Testes

`ferramentas/testar.sh` (rodado 3 vezes: depois de cada mudança, sem repetir em
seguida):

```
Executed 136 tests, with 0 failures (0 unexpected) in 0.715 (0.715) seconds
```

A primeira rodada falhou com 4 erros em `ProporcoesTests.testCarregaOsDoisCorpos`
(os números antigos do braço); depois de atualizar o teste, tudo passa.
`testOsOitoExerciciosValidamNosTresCorpos` passou nas três rodadas — os exercícios
continuam válidos nos dois humanos novos.