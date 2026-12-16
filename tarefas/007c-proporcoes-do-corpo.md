# Tarefa 007c — O esqueleto do Core com as medidas do corpo humano

Sua 007b achou a causa certa (relatório, dúvida 1): o humano não tem as medidas
do Core (braço da mulher ~20% menor, pé curto, tronco com curva). Por isso as
costas arqueavam, a mão não chegava na barra e o corpo flutuava no supino.

Decisão: **o Core passa a usar as medidas de cada corpo**. O movimento (ângulos
das articulações, alvos das mãos, âncora) continua o mesmo; só os comprimentos
mudam. Assim, depois (007d), mirar cada osso no ponto do Core fica exato.

## Parte A — medir (Blender)

`ferramentas/avatar/medir_proporcoes.py <sexo>` → `Dados/avatar/proporcoes-<sexo>.json`:
```json
{ "corpo": "mulher", "deslocamentos": { "coluna": [x, y, z], "...": [] } }
```
Um deslocamento por `Ponto` (menos `quadril`), do PAI para o filho, em
coordenadas do Core (`core = (x, z, −y)` a partir do Blender), na pose de
repouso do Core: tronco em pé com a curva NATURAL do humano (use os vetores
medidos, com z), braços e pernas esticados para BAIXO — para os membros grave
`[0, −comprimento, 0]`. Correspondência (rig `default`, pose de descanso):

| Ponto | onde no humano |
|---|---|
| quadril | cabeça de `root` |
| coluna | cauda de `spine04` |
| peito | cauda de `spine02` |
| pescoco | cabeça de `neck01` |
| cabeca | cabeça de `head` |
| topoCabeca | z máximo da malha do corpo, em cima da cabeça |
| ombroX | cabeça de `upperarm01.X` (vetor medido a partir do peito) |
| cotoveloX | cabeça de `lowerarm01.X` (comprimento) |
| punhoX | cabeça de `wrist.X` (comprimento) |
| maoX | cabeça de `finger3-1.X` (comprimento a partir do punho) |
| coxaX | cabeça de `upperleg01.X` (vetor medido a partir do quadril) |
| joelhoX | cabeça de `lowerleg01.X` (comprimento) |
| tornozeloX | cabeça de `foot.X` (comprimento) |
| calcanharX | [0, −altura do tornozelo ao chão, −(do tornozelo até o fim do calcanhar do sapato)] |
| pontaPeX | [0, −altura do tornozelo ao chão, +(do tornozelo até a ponta do sapato)] |

Para o sapato, use a malha `shoes02` (vértices de z < 0,02). Gere os dois
arquivos (mulher e homem) e imprima a tabela no relatório, ao lado dos valores
atuais do Core (`Ponto.deslocamento`).

## Parte B — Core

1. `Proporcoes` (Codable, só Foundation): `deslocamentos: [Ponto: Vetor3]`, com
   `deslocamento(_ ponto:)` que cai no `Ponto.deslocamento` quando falta;
   `static let padrao` (vazio = as medidas de hoje) e `static func carregar(url:)`.
2. `Esqueleto(proporcoes:)`; `Esqueleto.padrao` continua idêntico. `posicoes`
   usa `proporcoes.deslocamento(ponto)` em vez de `ponto.deslocamento`.
3. `BracoIK`: hoje L1 = 0,29 e L2 = 0,35 fixos. Passe a calcular do esqueleto em
   uso (L1 = |cotovelo|, L2 = |punho| + |mao|, fração do punho = |punho|/L2).
   Procure TODO lugar do Core que usa `ponto.deslocamento` ou esses números e
   faça vir do esqueleto (`AnimacaoPose`, âncora, validação, alvos).
4. `previa`: terceiro argumento opcional = caminho de um `proporcoes-*.json`
   (`previa x.json 48 /projeto/Dados/avatar/proporcoes-mulher.json`).
   `ferramentas/quadros.sh Dados/exercicios/x.json 48 mulher` já passa isso.
5. Testes novos: o `padrao` dá exatamente as posições de antes; um esqueleto
   com braço mais curto tem o cotovelo/punho nas distâncias novas; o `BracoIK`
   alcança um alvo alcançável com os comprimentos novos; carregar os dois JSON.
   Todos os testes antigos continuam passando sem mudar nenhum.

Rode `ferramentas/quadros.sh` dos 8 exercícios para os 2 corpos e confira que
`problemas` vem vazio. Não mexa em `App/` nem nos scripts de animação (007d).
Arquivos ≤ ~200 linhas. Entrega: `tarefas/007c-relatorio.md`.
