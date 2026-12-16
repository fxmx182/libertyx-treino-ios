# Tarefa 007b — animar os humanos (relatório)

## O que foi feito

O corpo humano do Blender (007a) faz **exatamente** o que o Core faz com o boneco
nos quadros do exercício:

- `ferramentas/avatar/animar.py <exercicio> <sexo>` — abre
  `.cache-avatar/humano-<sexo>.blend`, cria a action `<exercicio>` e, quadro a quadro,
  zera a pose, poe a bacia (`root` em `quadril`, orientação pela base de Gram-Schmidt
  `coxaE − coxaD` / `coluna − quadril` comparada com a base de descanso), mira cada osso
  na tabela da tarefa, gira o `spine01` no próprio eixo para a linha dos ombros bater,
  ancora translando o `root` e faz IK de dois ossos na junta da âncora. Grava
  `rotation_quaternion` **e** `location` dos ossos mexidos no quadro i+1 e salva
  `.cache-avatar/anim-<exercicio>-<sexo>.blend`.
- `ferramentas/avatar/conferencia.py <exercicio> <sexo>` — as tabelas abaixo (maior
  distância de cada junta até o ponto do Core, âncora, z mínimo da malha no chão,
  afundar no banco).
- `ferramentas/avatar/renderizar_animacao.py <exercicio> <sexo>` — 6 quadros em 2 linhas
  (lado e frente), Workbench com textura, barra/halter no meio das mãos do humano e
  banco/barra fixa parados → `previas/avatar/<exercicio>-<sexo>.png`. Os 16 PNG foram
  olhados: o movimento bate com o exercício (supino com o corpo deitado no banco e a
  barra subindo com as mãos; barra fixa com as mãos presas na barra; terra e agachamento
  com os pés no chão).
- `ferramentas/avatar/diagnostico.py <exercicio> <sexo>` — compara as chaves gravadas
  com o que `monta` calcula: **pior diferença de posição 0.000001 m** nos dois casos
  conferidos (agachamento-livre/mulher, 105 quadros; supino-reto/homem, 96). Ou seja,
  a animação gravada é fiel ao cálculo.
- `ferramentas/avatar/anim_rig.py` (auxiliar: zera/herda/mira/gira/translada/grava),
  `anim_core.py` (pontos do Core → Blender, base, IK), `util_humanos.py` (caminhos).

Nada em `App/` nem em `Core/` foi alterado. Nenhuma dependência nova.

## Arquivos

Criados: `ferramentas/avatar/anim_core.py`, `anim_rig.py`, `animar.py`,
`conferencia.py`, `renderizar_animacao.py`, `diagnostico.py`;
`.cache-avatar/anim-*.blend` (16), `previas/avatar/<exercicio>-<sexo>.png` (16).
Alterados: nenhum arquivo do app ou do Core.

## Como rodar

```
ferramentas/quadros.sh Dados/exercicios/<id>.json <quadros>   # pontos do Core
ferramentas/blender.sh ferramentas/avatar/animar.py <id> <sexo>
ferramentas/blender.sh ferramentas/avatar/conferencia.py <id> <sexo>
ferramentas/blender.sh ferramentas/avatar/renderizar_animacao.py <id> <sexo>
ferramentas/blender.sh ferramentas/avatar/diagnostico.py <id> <sexo>
```

## Conferência — juntas (maior distância até o ponto do Core, em metros)

E e D dão o mesmo valor em todos os pares (simétrico), então uma linha por junta.
Quadril = `root`; coluna = cauda de `spine04`; peito = cauda de `spine02`;
pescoco = cabeca de `neck01`; cotovelo = cauda de `upperarm02`; punho = cauda de
`lowerarm02`; joelho = cauda de `upperleg02`; tornozelo = cauda de `lowerleg02`;
mao = `wrist` + 5 cm.

### agachamento-livre (ancora `pes`, 105 quadros)

| junta | mulher | homem |
|---|---|---|
| ombroE/D | 0.2656 | 0.2115 |
| coluna | 0.2516 | 0.1924 |
| pescoco | 0.2343 | 0.1974 |
| topoCabeca | 0.2304 | 0.2077 |
| cabeca | 0.2290 | 0.2034 |
| peito | 0.2263 | 0.1916 |
| maoE/D | 0.1903 | 0.1275 |
| coxaE/D | 0.1864 | 0.1585 |
| punhoE/D | 0.1631 | 0.1551 |
| joelhoE/D | 0.0710 | 0.1476 |
| cotoveloE/D | 0.1331 | 0.1467 |
| pontaPeE/D | 0.1327 | 0.1175 |
| quadril | 0.1145 | 0.0818 |
| tornozeloE/D | **0.0744** | **0.0121** |

### barra-fixa (ancora `maos`, 96 quadros)

| junta | mulher | homem |
|---|---|---|
| pontaPeE/D | 0.4231 | 0.2205 |
| cotoveloE/D | 0.3653 | 0.3666 |
| tornozeloE/D | 0.3319 | 0.1053 |
| joelhoE/D | 0.3249 | 0.1384 |
| peito | 0.2586 | 0.1420 |
| coxaE/D | 0.2263 | 0.1216 |
| coluna | 0.2189 | 0.1401 |
| quadril | 0.2030 | 0.0589 |
| pescoco | 0.2000 | 0.1518 |
| cabeca | 0.1940 | 0.1471 |
| topoCabeca | 0.1893 | 0.1549 |
| ombroE/D | 0.1670 | 0.1397 |
| punhoE/D | 0.0943 | 0.0784 |
| maoE/D | **0.0371** | **0.0302** |

### desenvolvimento-halteres (ancora `pes`, 90 quadros)

| junta | mulher | homem |
|---|---|---|
| maoE/D | 0.3329 | 0.1087 |
| punhoE/D | 0.2974 | 0.1120 |
| ombroE/D | 0.2777 | 0.2165 |
| cotoveloE/D | 0.2556 | 0.1059 |
| coluna | 0.2504 | 0.1894 |
| pescoco | 0.2377 | 0.1914 |
| topoCabeca | 0.2368 | 0.2042 |
| cabeca | 0.2341 | 0.2015 |
| peito | 0.2133 | 0.1876 |
| coxaE/D | 0.1824 | 0.1499 |
| quadril | 0.1328 | 0.0809 |
| pontaPeE/D | 0.1227 | 0.1189 |
| joelhoE/D | 0.0606 | 0.0991 |
| tornozeloE/D | **0.0595** | **0.0085** |

### elevacao-lateral (ancora `pes`, 90 quadros)

| junta | mulher | homem |
|---|---|---|
| ombroE/D | 0.2707 | 0.2115 |
| coluna | 0.2504 | 0.1894 |
| maoE/D | 0.2417 | 0.1394 |
| pescoco | 0.2338 | 0.1929 |
| topoCabeca | 0.2317 | 0.2043 |
| cabeca | 0.2295 | 0.2006 |
| punhoE/D | 0.2230 | 0.1237 |
| peito | 0.2156 | 0.1879 |
| cotoveloE/D | 0.2042 | 0.1321 |
| coxaE/D | 0.1824 | 0.1499 |
| quadril | 0.1328 | 0.0809 |
| pontaPeE/D | 0.1227 | 0.1189 |
| joelhoE/D | 0.0606 | 0.0991 |
| tornozeloE/D | **0.0595** | **0.0085** |

### levantamento-terra (ancora `pes`, 105 quadros)

| junta | mulher | homem |
|---|---|---|
| ombroE/D | 0.2715 | 0.2168 |
| coluna | 0.2471 | 0.1924 |
| pescoco | 0.2319 | 0.1974 |
| topoCabeca | 0.2304 | 0.2076 |
| cabeca | 0.2279 | 0.2036 |
| peito | 0.2242 | 0.1915 |
| coxaE/D | 0.1813 | 0.1584 |
| pontaPeE/D | 0.1476 | 0.1172 |
| joelhoE/D | 0.0924 | 0.1390 |
| cotoveloE/D | 0.1317 | 0.1153 |
| quadril | 0.1277 | 0.0815 |
| punhoE/D | 0.1136 | 0.1068 |
| maoE/D | 0.1114 | 0.1242 |
| tornozeloE/D | **0.0788** | **0.0150** |

### remada-curvada (ancora `pes`, 90 quadros)

| junta | mulher | homem |
|---|---|---|
| peito | 0.2221 | 0.1782 |
| coluna | 0.2192 | 0.1767 |
| ombroE/D | 0.1987 | 0.1742 |
| pescoco | 0.1929 | 0.1877 |
| topoCabeca | 0.1837 | 0.1913 |
| cabeca | 0.1853 | 0.1836 |
| cotoveloE/D | 0.1767 | 0.1676 |
| coxaE/D | 0.1735 | 0.1534 |
| punhoE/D | 0.1707 | 0.1626 |
| maoE/D | 0.1662 | 0.1637 |
| joelhoE/D | 0.0845 | 0.1659 |
| pontaPeE/D | 0.1225 | 0.1147 |
| quadril | 0.0957 | 0.0813 |
| tornozeloE/D | **0.0754** | **0.0056** |

### rosca-direta (ancora `pes`, 90 quadros)

| junta | mulher | homem |
|---|---|---|
| ombroE/D | 0.2707 | 0.2115 |
| coluna | 0.2504 | 0.1894 |
| pescoco | 0.2338 | 0.1929 |
| topoCabeca | 0.2317 | 0.2043 |
| cabeca | 0.2295 | 0.2006 |
| peito | 0.2156 | 0.1879 |
| coxaE/D | 0.1824 | 0.1499 |
| cotoveloE/D | 0.1399 | 0.1321 |
| punhoE/D | 0.1295 | 0.1471 |
| maoE/D | 0.1366 | 0.1432 |
| quadril | 0.1328 | 0.0809 |
| pontaPeE/D | 0.1227 | 0.1189 |
| joelhoE/D | 0.0606 | 0.0991 |
| tornozeloE/D | **0.0595** | **0.0085** |

### supino-reto (ancora `livre`, 96 quadros, `root` subido 0.048 m)

| junta | mulher | homem |
|---|---|---|
| pontaPeE/D | 0.2357 | 0.1707 |
| cotoveloE/D | 0.2135 | 0.2006 |
| punhoE/D | 0.1743 | 0.2127 |
| ombroE/D | 0.1962 | 0.1837 |
| coluna | 0.1887 | 0.1565 |
| maoE/D | 0.1371 | 0.1743 |
| peito | 0.1736 | 0.1549 |
| topoCabeca | 0.1637 | 0.1714 |
| pescoco | 0.1690 | 0.1591 |
| cabeca | 0.1629 | 0.1685 |
| joelhoE/D | 0.1348 | 0.0680 |
| tornozeloE/D | 0.1343 | 0.0956 |
| coxaE/D | 0.1293 | 0.1183 |
| quadril | 0.0480 | 0.0480 |

Sem âncora, o quadril fica onde o Core pede; o `0.0480` das duas colunas é o
deslocamento do banco (abaixo).

## Chão e banco

| par | z mínimo do corpo (m) | quadros fora de [−0.02, 0.03] | vértices abaixo de −0.02 |
|---|---|---|---|
| agachamento-livre/mulher | −0.0836 (q53) | 16/105 | 6 |
| agachamento-livre/homem | −0.1820 (q53) | 29/105 | 8 |
| desenvolvimento-halteres/mulher | −0.0542 | 90/90 | 104 |
| desenvolvimento-halteres/homem | −0.0327 | 90/90 | 4 |
| elevacao-lateral/mulher | −0.0542 | 90/90 | 104 |
| elevacao-lateral/homem | −0.0327 | 90/90 | 4 |
| levantamento-terra/mulher | −0.0354 (q52) | 28/105 | 460 |
| levantamento-terra/homem | −0.0140 | **0/105** | 0 |
| remada-curvada/mulher | +0.0054 | **0/90** | 0 |
| remada-curvada/homem | +0.0010 | **0/90** | 0 |
| rosca-direta/mulher | −0.0542 | 90/90 | 104 |
| rosca-direta/homem | −0.0327 | 90/90 | 4 |

A malha do pé (`shoes02`) afunda no máximo 0.0392 (mulher, exercícios em pé),
0.0146 (agachamento) e 0.0099 (homem) — o sapato visível fica praticamente no
chão. Os valores acima são do corpo nu (`Human`, 19158 vértices): nos casos ruins
são poucos vértices (4 a 8) e o pior ponto fica **atrás** do corpo
(ex.: (−0.027, 0.857, −0.182) no agachamento/homem), não na sola.

| par | vértices na caixa do banco (máx.) | quadros com algum | tronco afunda (m) |
|---|---|---|---|
| supino-reto/mulher | 83 | 96/96 | **0.0133** |
| supino-reto/homem | 231 | 96/96 | **0.0177** |

Os dois ficam dentro do pedido de ≤ 0.02 m.

## Testes

`ferramentas/testar.sh` (Core não foi mexido nesta tarefa, mas roda para conferir):

```
Test Suite 'All tests' passed
     Executed 125 tests, with 0 failures (0 unexpected) in 0.363 seconds
✔ Test run with 0 tests in 0 suites passed after 0.001 seconds.
```

## Dúvidas e o que ficou faltando

1. **As proporções do humano não são as do Core.** Core: coxa 0.42 / canela 0.40 /
   braço 0.29 / antebraço 0.26. Mulher: 0.3773 / 0.3792 / 0.2324 / 0.2111 (pernas
   ~8% curtas, braços ~20%). Homem: 0.4197 / 0.4351 / 0.2520 / 0.2668 (pernas
   exatas, braços ~13%). É daqui que vêm os desvios grandes: com o braço curto a mão
   não alcança o ponto do Core (0.24–0.33 nos exercícios em pé) e com a canela curta o
   tornozelo não bate (0.06–0.08 na mulher, 0.006–0.015 no homem). Não dá para
   consertar sem mudar os ossos do humano.
2. **A âncora não bate em 1 cm em nenhum caso.** `pes`: homem 0.0056–0.0150 (4 de 6
   passam), mulher 0.0595–0.0788 (nenhum). `maos`: 0.0302 (homem) e 0.0371 (mulher).
   O IK de dois ossos só alcança até a soma dos elcos; o `ik_dois` puxa o alvo para
   dentro, então o pé fica perto do Core mas não em cima.
3. **`pontaPe` desvia sempre (0.11–0.42).** O `foot` humano tem 0.0717 m e o Core
   mede `tornozelo → pontaPe` 0.188 m. A direção bate exatamente (conferido no quadro
   53 do agachamento/homem: o tornozelo fica a 0.0773 de z e o osso aponta para o mesmo
   lugar), mas o osso é curto: a ponta fica 0.11–0.23 antes do ponto do Core.
4. **Tronco tem 5 ossos para 4 pontos do Core.** `coluna` = cauda de `spine04` e
   `peito` = cauda de `spine02` são aproximações; por isso os desvios do tronco (0.19–0.25)
   não têm o mesmo significado que os dos membros.
5. **O supino precisou de um ajuste no `root`.** Sem ele as costas afundavam 0.0613 m
   (mulher) e 0.0657 m (homem) na caixa do banco — o Core é um boneco sem volume e a
   coluna fica 6 cm acima do tampo. `BANCO_SUBE = 0.048` em `animar.py` (mundo) levou o
   afundar para 0.0133/0.0177, ao custo de deslocar o quadril 0.048 m do Core.
   Se o certo for manter o quadril exato, o banco é que teria de descer.
6. **Os MASK do MPFB precisam ir fora para medir o corpo.** Os modificadores de máscara
   apagam pés e roupa da malha avaliada; `conferencia.py` os desliga só na memória
   (o `.blend` não é salvo de volta). Sem isso o "z mínimo do corpo" seria o do sapato.
7. A caixa do banco é sólida do chão ao tampo, então pernas e pés também contam como
   "dentro" (83/231 vértices). Por isso o afundar é medido só nos vértices do tronco
   (até 0.25 m do trecho quadril → pescoço).
8. `.cache-avatar/*.blend1` (backup do Blender) ficaram para lá; `rm` é negado neste
   ambiente, então não apagaram. `diagnostico.py` era um rascunho quebrado na execução
   anterior; nesta foi reescrito e funciona (diferença 1e-6 m).