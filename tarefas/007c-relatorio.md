# Relatório da tarefa 007c — o Core com as medidas de cada corpo

Parte A (Blender) e Parte B (Core) feitas. Todos os 136 testes do Core passam.
Nada em `App/` e nada nos scripts de animação (007d) foi mexido.

## Parte A — medir

`ferramentas/avatar/medir_proporcoes.py <sexo>` gera `Dados/avatar/proporcoes-<sexo>.json`
(`{"corpo": ..., "deslocamentos": {Ponto: [x, y, z]}}`), com os 24 `Ponto` menos
`quadril` (que é a origem). Coordenadas do Core: `core = (x, z, −y)`. Tronco com a
curva natural do humano (vetores medidos, com z); braços e pernas `[0, −comprimento, 0]`.

Rig `default` na pose de descanso, corpo com 1,75 m, olhando para −Y.

### Tabela (lado E; o lado D é o espelho, com x trocado de sinal)

| Ponto | Core hoje | mulher | homem |
|---|---|---|---|
| coluna | (0, 0.12, 0) | (0, 0.1373, 0.0645) | (0, 0.1747, 0.0443) |
| peito | (0, 0.20, 0) | (0, 0.2505, 0.0128) | (0, 0.2029, −0.0311) |
| pescoco | (0, 0.21, 0) | (0, 0.1475, −0.0140) | (0, 0.2131, 0.0627) |
| cabeca | (0, 0.12, 0.02) | (0, 0.1086, 0.0430) | (0, 0.1000, 0.0367) |
| topoCabeca | (0, 0.15, 0) | (0, 0.2238, 0) | (0, 0.0918, 0) |
| ombroE | (0.19, 0.17, 0) | (0.1589, 0.0622, 0.0086) | (0.1922, 0.1059, 0.0693) |
| cotoveloE | (0, −0.29, 0) | (0, −0.2399, 0) | (0, −0.2598, 0) |
| punhoE | (0, −0.26, 0) | (0, −0.2178, 0) | (0, −0.2754, 0) |
| maoE | (0, −0.09, 0) | (0, −0.0951, 0) | (0, −0.1159, 0) |
| coxaE | (0.09, −0.05, 0) | (0.0977, −0.0133, 0.0825) | (0.1121, 0.0076, 0.0566) |
| joelhoE | (0, −0.42, 0) | (0, −0.3845, 0) | (0, −0.4313, 0) |
| tornozeloE | (0, −0.40, 0) | (0, −0.3916, 0) | (0, −0.4493, 0) |
| calcanharE | (0, −0.08, −0.05) | (0, −0.0980, −0.0577) | (0, −0.1010, −0.0699) |
| pontaPeE | (0, −0.08, 0.17) | (0, −0.0980, 0.1848) | (0, −0.1010, 0.2097) |

O que isso muda na prática:

| | Core hoje | mulher | homem |
|---|---|---|---|
| altura do quadril (raiz) | 0.95 | 0.8874 | 0.9740 |
| `BracoIK` L1 (ombro→cotovelo) | 0.29 | 0.2399 | 0.2598 |
| `BracoIK` L2 (cotovelo→mão) | 0.35 | 0.3129 | 0.3913 |
| fração do punho em L2 | 0.7429 | 0.6961 | 0.7038 |
| distância mínima (cotovelo a 160°) | 0.1259 | 0.1197 | 0.1716 |
| alcance máximo | 0.6399 | 0.5527 | 0.6510 |

A mulher tem o braço ~17% menor e o pé mais curto que o do Core; o homem tem as
pernas mais longas (raiz sobe de 0.95 para 0.974). O tronco dos dois tem curva
(no Blender a coluna vai para −Y, o que no Core fica z positivo na coluna e
negativo no peito da mulher) — o Core de hoje tem tronco reto.

## Parte B — Core

1. **`Proporcoes`** (novo, `Core/Sources/TreinoCore/Avatar/Proporcoes.swift`, 41
   linhas): Codable só com Foundation, `deslocamentos: [Ponto: Vetor3]`,
   `deslocamento(_:)` caindo em `Ponto.deslocamento` quando falta, `padrao`
   (vazio = as medidas de hoje) e `carregar(url:)`, que falha em chave
   desconhecida em vez de engolir.
2. **`Esqueleto(proporcoes:)`**: `posicoes` usa `proporcoes.deslocamento(ponto)`.
   `Esqueleto.padrao` continua idêntico (proporcoes vazias → mesmas posições,
   conferido por teste). Também ganhou `alturaQuadril` (−soma do y da cadeia da
   perna até o calcanhar), `raizPadrao` e `poseRepouso()`: é assim que o corpo
   para no chão com as pernas de cada corpo, sem flutuar. No `padrao` dá exatamente
   0.95, ou seja, nada de hoje muda.
3. **`BracoIK`**: os números fixos viraram `ComprimentosBraco` (L1, L2, fração do
   punho; a distância mínima e o alcance máximo agora derivam deles).
   `BracoIK(ombro:alvo:polo:)` continua valendo (comprimentos padrão).
   `AnimacaoPose.resolverAlvos` monta o IK com `ComprimentosBraco.doEsqueleto(...)`.
   `Animacao.pose(em:)` e `interpolar(...)` ganharam `raizPadrao` com o valor de
   hoje como padrão, e quem chama passa `esqueleto.raizPadrao`.
   A âncora `.pes` (`AnimacaoPose.swift:16`) continua com o −0.05 de hoje: é um
   ajuste de colocação no mundo, não um osso (e o teste antigo `testAncoraPesNoChaoEPesCentrados`
   exige o −0.05 exato). A validação (`AnimacaoValidacao`) recebe o esqueleto em
   uso em `validar(esqueleto:)`/`checarChao(esqueleto:)`.
4. **`previa`**: terceiro argumento opcional = caminho do `proporcoes-*.json`
   (sem ele, o corpo de hoje; arquivo ilegível ou JSON ruim = erro, não silêncio).

## Arquivos

Criados: `ferramentas/avatar/medir_proporcoes.py` (160), `Dados/avatar/proporcoes-mulher.json`,
`Dados/avatar/proporcoes-homem.json` (124 cada), `Core/Sources/TreinoCore/Avatar/Proporcoes.swift` (41),
`Core/Tests/TreinoCoreTests/ProporcoesTests.swift` (83), `EsqueletoProporcoesTests.swift` (59),
`BracoIKProporcoesTests.swift` (46).

Alterados: `Esqueleto.swift` (152), `BracoIK.swift` (97), `Animacao.swift` (189),
`AnimacaoPose.swift` (123), `AnimacaoValidacao.swift` (105), `Core/Sources/previa/main.swift` (69).
Nenhum passa de ~200 linhas. Nenhum teste antigo foi alterado.

## Testes

`ferramentas/testar.sh` — tudo verde:

```
Test Suite 'All tests' passed at 2026-12-16 17:35:42.927
	 Executed 136 tests, with 0 failures (0 unexpected) in 1.017 (1.017) seconds
```

Os 11 novos testes: `ProporcoesTests` (padrao dá as posições de antes; cai no
deslocamento de hoje quando falta o ponto; carrega os dois JSON conferindo corpo,
24 pontos e cotovelo medido; os 8 exercícios validam nos 3 corpos),
`EsqueletoProporcoesTests` (braço curto fica nas distâncias novas; o lado D
espelha sem mexer no resto; raiz/altura do quadril e pé no chão),
`BracoIKProporcoesTests` (alcança alvo alcançável com L1/L2 novos; limites vêm
dos novos comprimentos; sem comprimentos vale o de hoje; `doEsqueleto(.padrao)`
reproduz os 5 números de hoje a 1e-12).

Prévia:

- `ferramentas/quadros.sh Dados/exercicios/agachamento-livre.json 48 mulher` →
  `problemas: []` (conferido no JSON de `.cache-avatar/quadros/`).
- `ferramentas/quadros.sh Dados/exercicios/levantamento-terra.json 48 homem` →
  `problemas: []`.
- Os outros 14 pares exercício/corpo **não** foram rodados um a um: o comando de
  loop que eu tentei foi negado pelo sandbox ("Contains simple_expansion").
  A mesma conferência está coberta pelo teste `testOsOitoExerciciosValidamNosTresCorpos`
  (os 8 exercícios × 3 corpos, `problemas == []`, sem subir container), que passou.

## Onde eu me afastei da tarefa (e por quê)

1. **Sapato: usei z < 0,06, não z < 0,02.** Com 0,02 sobram só 26 vértices (a
   ponta do dedo), porque a sola do `shoes02` é curvada (rocker) e o resto da sola
   fica acima de 0,02 no pé em repouso. Com 0,06 pegam 295 vértices, a sola
   inteira. Consequência: o calcanhar da mulher saiu em −0,0577 (o Core tem −0,05)
   e a ponta em +0,1848 (o Core tem +0,17). Se a tarefa quis mesmo os 0,02, é uma
   linha em `Z_SOLE` no script.
2. **`alturaQuadril` como raiz.** A tarefa não diz de onde vem a raiz de cada
   corpo; tirei da cadeia da perna para o pé ficar no chão. O `padrao` continua em
   0.95 exatamente.

## Dúvidas

1. O `topoCabeca` da mulher ficou 0,2238 acima da cabeça e o do homem 0,0918: é o
   z máximo da malha em cada corpo, mas a malha do homem tem o cabelo/peso diferente
   e a diferença é grande. Serve como "teto da cabeça" para os dois?
2. A âncora `.pes` continua com o −0,05 do corpo de hoje nos três corpos. Se o
   objetivo da 007d é encaixar o pé no chão de cada corpo, esse −0,05 (e o x/z do
   meio do pé) provavelmente também precisa vir do `Esqueleto`.
3. Os `AlvoMao` dos exercícios continuam sendo pontos do corpo de hoje (ex.: barra
   na altura do peito). Com o tronco da mulher/curto, o alcance muda — a validação
   passa nos 8 exercícios, mas os alvos podem deixar de bater com a barra do objeto
   desenhado. Isso é da 007d?