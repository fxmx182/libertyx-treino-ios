# 007f — animar v2: relatório

Tarefa: `tarefas/007f-animar-v2.md`. Feito em 2026-12-17.

## O que foi feito

1. **Consertei o `animar.py`, que estava quebrado.** A execução anterior deixou
   cópias duplicadas de `pe_chao.py`/`pegada_mao.py` dentro do `animar.py`,
   chamando `herda`, `girar`, `math` e `Quaternion` que nunca foram importados:
   `ferramentas/blender.sh ferramentas/avatar/animar.py rosca-direta homem` morria
   com `NameError: name 'herda' is not defined`. Apaguei as cópias e o arquivo
   passou a usar os imports reais (272 → 170 linhas). Foi o **único** código que
   mexi nesta execução — nada foi refatorado do que já funcionava.
2. **Rodei o pipeline inteiro** para os 8 exercícios nos 2 sexos: `quadros.sh`
   (16), `animar.py` (16 `.blend`), `renderizar_animacao.py` (16 PNG) e
   `conferencia.py` (16 tabelas, abaixo). Sem IK, sem `BANCO_SUBE`: cada osso gira
   em volta da própria cabeça para o vetor junta → junta do Core.
3. **Conferi o `MODO_QUADRIL` e deixei "meio".** Testei o modo literal do adendo
   (`"ponto"`: cauda do `root` no `quadril` do Core) no agachamento-livre/mulher:
   melhora só a cadeia da coluna (0,008/0,018) e piora todo o resto — 21 de 22
   juntas fora e a sola do pé fora em 96/105 quadros, porque o `root` aponta para
   trás. Reverti para `"meio"` e regravei aquele par; a medição ficou só em
   comentário no código.
4. **Olhei as prévias** (grade de 6 quadros, lado e frente). O movimento lê bem
   nos 16: agachamento desce com a barra nos ombros, supino deitado no banco com
   os braços estendendo, terra sobe a barra do chão ao quadril, barra-fixa sobe e
   desce, rosca e remada trazem a barra/halter até as mãos. Mãos fechadas na
   pegada e anilhas/halteres em arame na vista de lado.

## Arquivos

- **Alterado:** `ferramentas/avatar/animar.py` (cópicas duplicadas removidas;
  comentário medindo `MODO_QUADRIL`).
- **Gerados:** 16 `.cache-avatar/anim-<id>-<sexo>.blend`, 16
  `previas/avatar/<id>-<sexo>.png`, 16 `.cache-avatar/quadros/<id>-<sexo>.json`.
- **Inalterados:** `anim_rig.py`, `pe_chao.py`, `pegada_mao.py`, `conferencia.py`,
  `renderizar_animacao.py`, `objetos_previa.py`, todo o `Core` (nenhum teste
  mudou).

## Resumo da conferencia (16 pares, 105 quadros cada)

| par | ancora | juntas fora | pior junta | PES sola (min/max, fora) | BANCO | CONTATO |
|---|---|---|---|---|---|---|
| agachamento-livre/mulher | pes | 8/22 | coluna 0,0473 | −0,0044 / 0,0085 · 17/105 | — | — |
| agachamento-livre/homem | pes | 10/22 | topoCabeca 0,1409 | −0,0066 / 0,0081 · 33/105 | — | — |
| supino-reto/mulher | livre | 14/22 | coluna 0,0497 | — | afunda 0,0585 · flutua 0,0000 | 0,0021 OK |
| supino-reto/homem | livre | 14/22 | topoCabeca 0,1388 | — | afunda 0,0659 · flutua 0,0000 | 0,0013 OK |
| levantamento-terra/mulher | pes | 12/22 | coluna 0,0481 | −0,0003 / 0,0005 · 0/105 | — | anilha −0,0063 OK |
| levantamento-terra/homem | pes | 14/22 | topoCabeca 0,1404 | −0,0027 / 0,0019 · 0/105 | — | anilha −0,0411 **FORA** |
| rosca-direta/homem | pes | 11/22 | topoCabeca 0,1459 | 0,0000 · 0/105 | — | — |
| rosca-direta/mulher | pes | 8/22 | coluna 0,0462 | 0,0000 · 0/105 | — | — |
| desenvolvimento-halteres/homem | pes | 13/22 | topoCabeca 0,1422 | 0,0000 · 0/105 | — | — |
| desenvolvimento-halteres/mulher | pes | 10/22 | coluna 0,0462 | 0,0000 · 0/105 | — | — |
| elevacao-lateral/homem | pes | 10/22 | topoCabeca 0,1459 | 0,0000 · 0/105 | — | — |
| elevacao-lateral/mulher | pes | 8/22 | coluna 0,0462 | 0,0000 · 0/105 | — | — |
| remada-curvada/homem | pes | 14/22 | topoCabeca 0,1438 | ~0,0000 · 0/105 | — | barra-tronco 0,3723 **FORA** |
| remada-curvada/mulher | pes | 8/22 | coluna 0,0471 | ~0,0000 · 0/105 | — | 0,3556 **FORA** |
| barra-fixa/homem | maos | 14/22 | topoCabeca 0,1418 | — | — | — |
| barra-fixa/mulher | maos | 12/22 | coluna 0,0497 | — | — | — |

Limite de junta: ≤ 0,015 m. Limite do pé: ±0,005. BANCO ≤ 0,02.

## Tabelas por par (máximo em metros, e o quadro onde ocorre)

**agachamento-livre/mulher** — 8/22 fora; PES 17/105 fora
FORA: coluna 0,0473 · quadril 0,0370 · topoCabeca 0,0331 · ombroE/D 0,0211 ·
peito 0,0211 · pescoco 0,0211 · cabeca 0,0163
OK: pontaPeE/D 0,0105 · tornozeloE/D 0,0041 · joelhoE/D 0,0041 · punhoE 0,0033 ·
punhoD 0,0031 · cotoveloE/D 0,0030 · coxaE/D 0,0028 · maoE 0,0021 · maoD 0,0017

**agachamento-livre/homem** — 10/22 fora; PES 33/105 fora
FORA: topoCabeca 0,1409 · coluna 0,0603 · quadril 0,0441 · cabeca 0,0411 ·
ombroE/D 0,0405 · pescoco 0,0405 · peito 0,0405 · maoE 0,0171 · maoD 0,0150
OK: pontaPeE/D 0,0123 · punhoE 0,0106 · cotoveloE/D 0,0074 · punhoD 0,0065 ·
tornozeloE/D 0,0034 · joelhoE/D 0,0031 · coxaE/D 0,0026

**supino-reto/mulher** — 14/22 fora; BANCO afunda 0,0585 / flutua 0,0000
FORA: coluna 0,0497 · quadril 0,0393 · topoCabeca 0,0313 · punhoE 0,0300 ·
maoE 0,0294 · peito 0,0219 · ombroE/D 0,0219 · pescoco 0,0219 · cotoveloE/D
0,0207 · punhoD 0,0196 · maoD 0,0177 · cabeca 0,0168
OK: pontaPeE/D 0,0086 · joelhoE/D 0,0030 · tornozeloE/D 0,0003 · coxaE/D 0,0000

**supino-reto/homem** — 14/22 fora; BANCO afunda 0,0659 / flutua 0,0000
FORA: topoCabeca 0,1388 · coluna 0,0626 · punhoE 0,0556 · maoE 0,0536 ·
quadril 0,0464 · cabeca 0,0417 · peito 0,0412 · ombroE/D 0,0412 · pescoco 0,0412 ·
cotoveloE/D 0,0382 · punhoD 0,0365 · maoD 0,0272
OK: pontaPeE/D 0,0108 · joelhoE/D 0,0018 · tornozeloE/D 0,0001 · coxaE/D 0,0000

**levantamento-terra/mulher** — 12/22 fora; PES 0/105 fora; anilha −0,0063 OK
FORA: coluna 0,0481 · quadril 0,0379 · topoCabeca 0,0351 · ombroE/D 0,0222 ·
peito 0,0222 · pescoco 0,0222 · cabeca 0,0176 · punhoE 0,0162 · punhoD 0,0159 ·
cotoveloE/D 0,0157
OK: maoE 0,0142 · maoD 0,0139 · pontaPeE/D 0,0102 · coxaE/D 0,0045 ·
joelhoE/D 0,0037 · tornozeloE/D 0,0028

**levantamento-terra/homem** — 14/22 fora; PES 0/105 fora; anilha −0,0411 FORA
FORA: topoCabeca 0,1404 · coluna 0,0619 · quadril 0,0456 · cabeca 0,0418 ·
peito/pescoco/ombroE/D 0,0413 · punhoE 0,0357 · punhoD 0,0349 · cotoveloE/D
0,0342 · maoE/D 0,0260
OK: pontaPeE/D 0,0112 · coxaE/D 0,0017 · joelhoE/D 0,0016 · tornozeloE/D 0,0007

**rosca-direta/homem** — 11/22 fora; PES 0/105 fora
FORA: topoCabeca 0,1459 · coluna 0,0590 · quadril 0,0429 · cabeca 0,0419 ·
pescoco/ombroE/D/peito 0,0414 · maoD 0,0325 · maoE 0,0324 · punhoE 0,0155
OK: punhoD 0,0144 · cotoveloE/D 0,0121 · pontaPeE/D 0,0117 · coxaE/D 0,0036 ·
joelhoE/D 0,0019 · tornozeloE/D 0,0019

**rosca-direta/mulher** — 8/22 fora; PES 0/105 fora
FORA: coluna 0,0462 · topoCabeca 0,0373 · quadril 0,0358 · ombroE/D 0,0223 ·
peito 0,0223 · pescoco 0,0223 · cabeca 0,0182
OK: maoD 0,0092 · maoE 0,0091 · pontaPeE/D 0,0089 · punhoE 0,0083 · punhoD 0,0080 ·
cotoveloE/D 0,0072 · coxaE/D 0,0035 · joelhoE/D 0,0009 · tornozeloE/D 0,0008

**desenvolvimento-halteres/homem** — 13/22 fora; PES 0/105 fora
FORA: topoCabeca 0,1422 · coluna 0,0590 · quadril 0,0429 · cabeca 0,0420 ·
pescoco/peito/ombroE/D 0,0414 · maoE 0,0386 · punhoE 0,0319 · maoD 0,0273 ·
cotoveloE/D 0,0169
OK: punhoD 0,0120 · pontaPeE/D 0,0117 · coxaE/D 0,0036 · joelhoE/D 0,0019 ·
tornozeloE/D 0,0019

**desenvolvimento-halteres/mulher** — 10/22 fora; PES 0/105 fora
FORA: coluna 0,0462 · quadril 0,0358 · topoCabeca 0,0343 ·
peito/pescoco/ombroE/D 0,0220 · maoE 0,0188 · punhoE 0,0188 · cabeca 0,0173
OK: cotoveloE/D 0,0102 · pontaPeE/D 0,0089 · punhoD 0,0078 · maoD 0,0061 ·
coxaE/D 0,0035 · joelhoE/D 0,0009 · tornozeloE/D 0,0008

**elevacao-lateral/homem** — 10/22 fora; PES 0/105 fora
FORA: topoCabeca 0,1459 · coluna 0,0590 · quadril 0,0429 · cabeca 0,0419 ·
pescoco/ombroE/D/peito 0,0414 · maoD 0,0323 · maoE 0,0322
OK: punhoD 0,0124 · cotoveloE/D 0,0122 · punhoE 0,0121 · pontaPeE/D 0,0117 ·
coxaE/D 0,0036 · joelhoE/D 0,0019 · tornozeloE/D 0,0019

**elevacao-lateral/mulher** — 8/22 fora; PES 0/105 fora
FORA: coluna 0,0462 · topoCabeca 0,0373 · quadril 0,0358 · ombroE/D 0,0223 ·
peito 0,0223 · pescoco 0,0223 · cabeca 0,0182
OK: maoD 0,0092 · maoE 0,0091 · pontaPeE/D 0,0089 · cotoveloE/D 0,0073 ·
punhoD 0,0072 · punhoE 0,0071 · coxaE/D 0,0035 · joelhoE/D 0,0009 ·
tornozeloE/D 0,0008

**remada-curvada/homem** — 14/22 fora; PES 0/105 fora; barra-tronco 0,3723 FORA
FORA: topoCabeca 0,1438 · coluna 0,0595 · quadril 0,0432 · cabeca 0,0387 ·
peito/ombroE/D/pescoco 0,0382 · maoE 0,0345 · punhoE 0,0276 · maoD 0,0259 ·
punhoD 0,0258 · cotoveloE/D 0,0248
OK: pontaPeE/D 0,0121 · coxaE/D 0,0041 · joelhoE/D 0,0025 · tornozeloE/D 0,0024

**remada-curvada/mulher** — 8/22 fora; PES 0/105 fora; barra-tronco 0,3556 FORA
FORA: coluna 0,0471 · quadril 0,0368 · topoCabeca 0,0349 · ombroE/D 0,0194 ·
peito/pescoco 0,0194 · cabeca 0,0152
OK: maoE 0,0145 · punhoE 0,0141 · punhoD 0,0126 · cotoveloE/D 0,0123 ·
maoD 0,0106 · pontaPeE/D 0,0091 · coxaE/D 0,0035 · joelhoE/D 0,0012 ·
tornozeloE/D 0,0008

**barra-fixa/homem** — 14/22 fora (ancora `maos`, sem medição de pé)
FORA: topoCabeca 0,1418 · maoE 0,0665 · punhoE 0,0632 · coluna 0,0626 ·
quadril 0,0464 · cabeca 0,0417 · ombroE/D/pescoco/peito 0,0412 · maoD 0,0377 ·
cotoveloE/D 0,0319 · punhoD 0,0191
OK: pontaPeE/D 0,0103 · joelhoE/D 0,0018 · tornozeloE/D 0,0017 · coxaE/D 0,0000

**barra-fixa/mulher** — 12/22 fora (ancora `maos`, sem medição de pé)
FORA: coluna 0,0497 · quadril 0,0393 · punhoE 0,0350 · maoE 0,0350 ·
topoCabeca 0,0349 · ombroE/D 0,0220 · peito 0,0220 · pescoco 0,0220 ·
cotoveloE/D 0,0176 · cabeca 0,0175
OK: maoD 0,0119 · punhoD 0,0109 · pontaPeE/D 0,0080 · joelhoE/D 0,0030 ·
tornozeloE/D 0,0030 · coxaE/D 0,0000

## O pedido de ≤ 1,5 cm não fecha: a causa

Investiguei antes de seguir, como a tarefa pede. O erro **não** é de mapeamento
junta → osso (`casamento.py` já mostra que a conferencia escolhe o ponto mais
próximo do rig: `coluna` → cauda de `spine05` = 0,0472 contra `spine04` = 0,0477,
praticamente empate). É um deslocamento rígido da coluna em relação ao quadril:

- O Core põe o `quadril` **5,0 cm acima** das articulações do quadril
  (`Dados/avatar/proporcoes-mulher.json`: `coxaE` = (0,091, −0,05, 0) em relação
  ao `quadril`).
- A base da coluna do rig (cauda do `root`) fica só **1,14 cm** acima delas.
- Sobram **~3,9 cm** de conflito — e é exatamente o erro medido no `quadril`
  (0,037 na mulher, 0,043–0,046 no homem). Tudo acima do `spine02` herda o mesmo
  offset (`peito`/`pescoco`/`ombro` 0,019–0,041), e o `topoCabeca` agrava porque o
  osso da cabeça é comprido (0,14 no homem).

Nenhuma colocação rígida do `root` satisfaz as duas convenções ao mesmo tempo: o
modo `"ponto"` resolve a coluna (0,008) e quebra tudo abaixo (21/22 juntas fora,
sola do pé fora em 96/105 quadros). Um meio-termo ficaria acima de 1,5 cm em
qualquer junta, e transladar a coluna em relação à bacia deformaria a cintura de
forma visível. **Precisa de decisão de auditoria** (ou de ajustar o `quadril` no
Core, que é o que está 5 cm fora do rig). Não forcei nada: os números acima são o
resultado real.

As pernas fecham bem em toda parte (coxa ≤ 0,0045, joelho ≤ 0,0037, tornozelo ≤
0,0041, ponta do pé ≤ 0,0123). O que fica acima do limite nos membros são o braço
e a mão nos exercícios com objeto (barra-fixa maoE 0,0665; supino punhoE 0,0556;
rosca/elevação-lateral maoD ~0,032).

## Testes

`ferramentas/testar.sh` (da raiz, sem pipe) — tudo passa:

```
Test Suite 'Debug-linux-x86_64.xctest' passed at 2026-12-16 20:35:19.792
	 Executed 140 tests, with 0 failures (0 unexpected) in 1.379 (1.379) seconds
Test Suite 'All tests' passed at 2026-12-16 20:35:19.792
	 Executed 140 tests, with 0 failures (0 unexpected) in 1.379 (1.379) seconds
```

Nenhuma alteração no `Core`, nenhum teste mexido.

## Dúvidas e o que ficou faltando

- **Tronco fora do limite em todos os 16 pares** (o pedido era ≤ 0,015). Causa
  acima; aguardo decisão antes de mexer no rig ou no Core.
- **Banco afunda 0,0585/0,0659** (pedido ≤ 0,02) no supino, nos dois sexos. É o
  mesmo offset da coluna: o tampo sai do `ponto` do Core e o tronco do humano fica
  mais baixo. **Não flutua** em nenhum quadro (0,0000), e o contato barra → peito
  passa (0,0013 homem, 0,0021 mulher, limite 0,04).
- **Anilha do terra/homem −0,0411** (limite −0,01..0,02): no quadro 0 a barra do
  Core está mais baixa que o raio da anilha, então a anilha passa 4 cm do chão. No
  terra/mulher passa (−0,0063). A constant de subida só põe a **sola** em z = 0.
- **Barra da remada 0,37/0,36 do tronco** (limite ≤ 0,08): a animação do Core não
  leva a barra até a barriga — ela fica na altura das coxas o movimento inteiro
  (as prévias mostram isso). Não é o humano que falha; o contato esperado pelo
  adendo simplesmente não acontece nesse exercício.
- **Pé fora do ±0,005**: agachamento/mulher 17/105 e agachamento/homem 33/105
  quadros (máx 0,008). A constant é uma média de todos os quadros, então em parte
  do ciclo a sola fica até 8 mm acima do chão. Os outros `pes` fecham em 0/105.
- **`mao` é um proxy fixo** (`wrist` + 9 cm). Em exercício com objeto o desvio fica
  entre 0,014 e 0,067 e não consegui isolar quanto é do segmento punho → mão do
  Core versus o quanto é da rotação do antebraco na pegada. Ficou registrado.
- Só rodei o `App/` no CI do macOS (não dá para testar aqui); nada do `App` mudou.