# Tarefa 007e2 — ponto do quadril e contatos (relatório)

## Parte 1 — quadril novo no `medir_proporcoes.py` + JSONs regenerados

`quadril` virou o ponto médio das cabeças de `upperleg01.L/.R` + 0,05 m para
cima (pose de descanso), e a `coluna` é medida a partir dele. O antigo ficava
~8 cm atrás das articulações (a cabeça do `root`), fazendo toda dobra girar em
volta do ponto errado.

JSONs regenerados com o Blender: `coxaE` = [±meia-largura, −0,05, 0] nos dois
corpos (mulher: 0,099/−0,05/0; homem: 0,112/−0,05/0), como a tarefa pede.

### Arquivos alterados
- `ferramentas/avatar/medir_proporcoes.py` — ponto `quadril` novo, coluna a
  partir dele.
- `Dados/avatar/proporcoes-mulher.json`, `proporcoes-homem.json` — regenerados.

## Parte 2 — comentário sobre o `root` nos scripts de animação

`ferramentas/avatar/animar.py` e `ferramentas/avatar/anim_rig.py` ganharam a
nota: o `root` do rig NÃO fica no ponto `quadril`; posicionar a cabeça do
`root` em `quadril_core + R_bacia · (cabeça_root − quadril_humano)`, com os dois
vetores medidos no repouso.

## Parte 3 — alvo no MUNDO usa IK no corpo

Em `AnimacaoPose.swift`, alvos `referencial: tronco` continuam copiado
(direções angulares do padrão, 007e). Alvos de mundo viram o MESMO ponto do
mundo que o padrão usa: o alvo tronco é convertido (`mundoDoPadrao`: posição do
peito do padrão + rotação do peito do padrão aplicadas ao offset) e o `BracoIK`
roda no corpo para esse ponto (comprimentos do corpo, polo da rotação do peito
do padrão). Com o padrão nada muda.

### Arquivos alterados
- `Core/Sources/TreinoCore/Avatar/AnimacaoPose.swift` (190 linhas).

## Parte 4 — pé no chão

`Core/Sources/TreinoCore/Avatar/PernaIK.swift` (NOVO, 76 linhas):
- `IkDoisEtcossos` — a matemática do `BracoIK` generalizada para dois elcos
  (extraída de `BracoIK.swift`, sem mudar o resultado dos braços: os testes
  antigos de `BracoIK` passam intactos). Braços continuam usando `BracoIK`.
- `pesNoChao` (roda só quando `ancora == .pes` e o corpo não é o padrão): se
  em `D` um pé está apoiado (menor y de calcanhar/ponta ≤ 0,01) e no corpo
  ficou fora (> 0,01 ou < −0,01), corrige a perna com IK: quadril fixo, polo =
  direção do joelho de `D` (joelho dobra para o lado certo), alvo = tornozelo de
  `D`. Calcanhar/ponta seguem rigidamente com o tornozelo novo.

## Testes novos

`Core/Tests/TreinoCoreTests/AnimacaoCorpoTests.swift` (123 linhas), ganhou:
- `testAlvoNoMundoVaiAoPontoDoPadrao` — corpo com tronco curto, alvo de maoE no
  mundo: a mão fica no ponto do mundo interpolado do trecho (1e-6, 2 instantes);
- `testPeForaVoltaParaAPosicaoDeD` — corpo com canela E 0,50 e D 0,40 (padrão),
  pernas retas, `ancora: .pes`: em `D` os pés ficam no chão; no corpo o pé E sai
  0,10 acima e é corrigido — tornozelo E cai EXATO na posição do tornozelo de
  `D` (1e-6) e o calcanhar volta ao chão (≤ 0,01).

## Testes

`ferramentas/testar.sh`:

```
Executed 140 tests, with 0 failures (0 unexpected) in 0.984 (0.984) seconds
Test run with 0 tests in 0 suites passed after 0.001 seconds.
```

Todos passam (140 = 138 antigos + 2 novos; o antigo `AnimacaoCorpoTests` tinha
2 testes, agora 4). Nenhum teste antigo foi alterado ou enfraquecido.

## Dúvidas / o que ficou faltando

- Na geometria de teste, o pé D também fica 0,10 acima (porque a raiz sobe com a
  canela E mais longa), mas a perna D (0,82) não alcança o tornozelo de `D`
  (distância 0,92) — o IK é limitado ao alcance, então o pé D não foi corrigido
  (fica onde a FK o deixou). O teste só exige o pé E. Em corpos reais (canelas
  quase iguais) os dois pés ficam próximos do chao e a correção cobre os dois.
- O limite `maximo = l1 + l2 − 0,0001` mantém o joelho sempre flexionado de
  verdade; num pé a distância exata de alcance o tornozelo fica 0,0001 abaixo do
  alvo (invisível).
- `DiagnosticoPeTests.swift` (arquivo temporário usado para depurar a
  geometria) foi esvaziado — o `rm` está bloqueado pelo ambiente, então ficou
  com só um comentário. Pode ser apagado à mão.
- As correções do pé só rodam com `ancora: .pes` (como a tarefa descreve);
  animações `livre`/`maos` não têm garantia de pé no chão.
- Validação visual no Blender dos exercícios que falhavam (remada, terra,
  supino) fica para a 007f.