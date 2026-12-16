# Tarefa 007e — Transferir o movimento aprovado para o corpo humano

Situação: com as medidas dos humanos (007d), braços e pernas já batem com o Core,
mas os ALVOS das mãos (barra no trapézio, barra no chão…) foram calibrados no
tronco do esqueleto padrão e, no tronco humano, a barra sai do lugar
(`biomecanica` acusa barra 13 cm acima dos ombros, braço dobrado no terra etc.).

Decisão: o corpo humano **copia o movimento aprovado**, não recalcula os alvos.

## Parte A — Core (`AnimacaoPose.swift` e o que mais precisar)

Em `Animacao.posicoes(em:esqueleto:)`, quando `esqueleto` NÃO é o `padrao`:
1. `D = posicoes(em: tempo, esqueleto: .padrao)` — o movimento aprovado (com IK).
2. Pose de ângulos do instante (a mesma) → FK no esqueleto do corpo → âncora
   (`pes`/`maos`/`livre`) com os pontos DO CORPO (como hoje).
3. Braços com alvo: NÃO rode o IK de novo. Para cada braço com alvo, pegue em
   `D` as direções unitárias ombro→cotovelo, cotovelo→punho e punho→mao e
   reconstrua no corpo: `cotovelo = ombro_corpo + d1·L1_corpo`,
   `punho = cotovelo + d2·L2_corpo`, `mao = punho + d3·L3_corpo` (L = comprimentos
   do corpo). Os ângulos dos braços ficam iguais aos aprovados.
4. Com o `padrao`, o resultado tem de ser IDÊNTICO ao de hoje (todos os testes
   antigos passam sem mudança).
Testes novos: com um corpo de tronco 5 cm mais curto, o ângulo do cotovelo
(ombro-cotovelo-punho) é igual ao do padrão no mesmo instante (±0,5°); com o
padrão nada muda.

## Parte B — tronco do humano (Blender)

Em `gerar_humanos.py`/`buscar_pesos.py`, junte o alvo
`torso/torso-scale-vert-incr|decr.target.gz` à busca: altura do quadril (cabeça
do `root`) até a linha dos ombros (média das cabeças de `upperarm01.L/.R`) =
**0,49 m** (±0,015), como no Core. Gere os dois corpos de novo, OLHE as imagens
(`renderizar_parado.py`) e rode `medir_proporcoes.py` para os dois.

`ferramentas/testar.sh` tem de passar. Arquivos ≤ ~200 linhas.
Entrega: `tarefas/007e-relatorio.md` (pesos, medidas, testes).
