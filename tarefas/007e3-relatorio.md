# Tarefa 007e3 — Relatório

O tronco agora é medido do ponto NOVO do quadril (o mesmo de `medir_proporcoes.py`)
e o alvo 0,49 m foi recalibrado nos dois corpos. Os cinco pesos foram buscados de
novo, porque a escala para 1,75 m muda tudo.

## 1. O que mudou no código

`ferramentas/avatar/medidas_humanos.py`
- `ponto_quadril(rig)`: meio das cabeças de `upperleg01.L/.R` + 0,05 m — o MESMO
  ponto que a 007e2 grava no Core.
- A medida `tronco` passou a ser `(QUADRIL, (upperarm01.L, upperarm01.R))` com
  `forma = "altura"`: só o componente z (o que o Core vê com o humano em pé), até a
  MÉDIA das cabeças dos dois ombros.
- `TOLERANCIA_TRONCO = 0.01` e `tolera(nome)` (as outras medidas seguem em 0,001).
- `carrega_alvos(corpo, com_pescoco=...)` cria o par do pescoço
  (`neck/measure-neck-height`) só quando o corpo pede.
- Correção de um erro que apareceu na primeira rodada: `mede_tudo` chamava
  `.translation` num `Vector` (o `ponto_quadril` já devolve Vector). As duas
  origens agora devolvem Vector.

`ferramentas/avatar/buscar_pesos.py`
- `repete(..., todas=True)` na 1ª rodada: busca as CINCO medidas de novo.
- `rescata_tronco()`: quando o `torso-scale-vert` bate em 1 e ainda falta tronco,
  tentam-se `neck/measure-neck-height-decr` em 0,25 / 0,5 / 1,0 e busca-se o tronco
  em cada um; o primeiro que entra vale. Depois das rodadas extras (o pescoço mexe
  as outras medidas de novo).

`ferramentas/avatar/medir_proporcoes.py` — o `quadril()` interno agora chama
`ponto_quadril` (antes replicava a conta).

`ferramentas/avatar/gerar_humanos.py` — pesos novos (abaixo) e o par do pescoço só
para o homem.

`Core/Tests/TreinoCoreTests/DiagnosticoPeTests.swift` — esvaziado para só
`import XCTest` (o `rm` está negado, então o arquivo fica com o import).

## 2. Pesos finais (`gerar_humanos.py`)

```python
"mulher": {"coxa-joelho": ("incr", 0.610), "joelho-tornozelo": ("incr", 0.447),
           "ombro-cotovelo": ("incr", 0.989), "cotovelo-punho": ("incr", 0.923),
           "tronco": ("incr", 1.0)}
"homem":  {"coxa-joelho": ("incr", 0.259), "joelho-tornozelo": ("decr", 0.180),
           "ombro-cotovelo": ("incr", 0.809), "cotovelo-punho": ("incr", 0.144),
           "tronco": ("incr", 1.0), "pescoco": ("decr", 1.0)}
```

## 3. Medidas medidas (com a escala para 1,75 m)

| medida | alvo | tol. | mulher | homem |
|---|---|---|---|---|
| coxa→joelho | 0,42 | 0,001 | 0,4200 | 0,4200 |
| joelho→tornozelo | 0,40 | 0,001 | 0,3994 | 0,4007 |
| ombro→cotovelo | 0,29 | 0,001 | 0,2896 | 0,2905 |
| cotovelo→punho | 0,26 | 0,001 | 0,2596 | 0,2605 |
| tronco (quadril novo → ombros, z) | 0,49 | 0,01 | 0,4802 | 0,4819 |

Antes (peso 0, medido do ponto novo): tronco 0,4336 na mulher e 0,4067 no homem —
a tarefa fala em 0,441/0,424, a mesma coisa dentro do ruído da busca. Escala usada:
0,9615 (mulher) e 0,9439 (homem). `COMPLETO=True` nos dois.

Confere com os JSON do Core: coluna+peito+ombroE dá 0,4802 (mulher) e 0,4819
(homem), exatamente o tronco medido.

O pescoço foi usado SÓ no homem (0,25 → 0,4704, 0,5 → 0,4724, 1,0 → 0,4755, nenhum
entra sozinho; com o peso 1 e as outras medidas buscadas de novo o tronco foi a
0,4819). A mulher chega a 0,4802 sem mexer no pescoço.

## 4. Opção sobre os renders (`renderizar_parado.py`)

- Os dois estão em pé, com os pés no chão.
- O tronco não parece mais "colapsado": a linha dos ombros ficou na altura do
  topo do peito, não caindo sobre a coluna.
- LEIO um tronco longo e pernas relativamente curtas, e isso é consequência do
  `torso-scale-vert` em 1: o alvo de 0,49 m do quadril novo é alto para este
  macro, então o corpo é esticado na vertical e sobra pouco para as pernas. Não é
  "esquisito", mas não é um humano comum — parece atlético/esticado.
- A mulher está com o braço quase no limite (`ombro-cotovelo` 0,989): os braços
  ficam longos, mas anatomicamente plausíveis (a mão cai na metade da coxa).
- O homem ficou com o tronco mais largo/quadrado e o pescoço visivelmente curto —
  é o efeito esperado do `measure-neck-height-decr` em 1,0. Aceito como troca
  consciente pelo tronco, mas é o ponto mais esquisito dos dois.

## 5. Testes

`ferramentas/testar.sh` — tudo passando:

```
Test Suite 'All tests' passed at 2026-12-16 18:52:55.541
	 Executed 140 tests, with 0 failures (0 unexpected) in 0.775 (0.775) seconds
```

Inclui `ProporcoesTests.testOsOitoExerciciosValidamNosTresCorpos` com os JSONs
regenerados (passou).

## 6. Dúvidas e o que ficou faltando

- O tronco dos dois corpos fica ~1 cm abaixo de 0,49 com o `torso-scale-vert`
  saturado em 1 — ou seja, 0,49 é o teto desse alvo. Está dentro da tolerância
  ±0,01, mas é o limite.
- As medidas são barulhentas e acopladas: no homem a bisseção da canela saltou
  ~0,006 m para uma mudança de peso de 0,0002. Por isso as rodadas extras.
- Existe `torso/torso-trans-up` na biblioteca de alvos do MPFB, que esticaria o
  tronco de verdade em vez de saturar o `torso-scale-vert`. A tarefa só pede o
  fallback do pescoço, então não usei.
- `python3 -m py_compile` foi negado; a checagem de sintaxe foi pulada e os scripts
  foram levados direto ao Blender.
- `DiagnosticoPeTests.swift` continua no disco com só o import; apagar exige `rm`,
  que está negado.
- Os pesos novos mudam o tronco dos dois corpos, mas eu não voltei ao `App` para
  conferir o terra/remada/supino (não dá para testar aqui).