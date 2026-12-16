# Tarefa 007e2 — Ponto do quadril e contatos (fecha a 007e)

A 007e funcionou: mulher 6/8 e homem 5/8 exercícios aprovados (antes 3/8).
Sobrou: remada (barra longe do abdômen), terra do homem (barra não sobe reta),
supino (pé 4–7 cm acima do chão; barra do homem não encosta no peito).

## Causa principal: o ponto `quadril` do humano

Hoje `quadril` = cabeça do osso `root`, que fica ATRÁS das articulações do
quadril: veja `coxaE` em `proporcoes-mulher.json` = [0.099, −0.013, **0.084**]
(8 cm para a frente!); no Core é [0.09, −0.05, 0]. Toda dobra do quadril gira
em volta do ponto errado.

1. `medir_proporcoes.py`: `quadril` = ponto médio das cabeças de
   `upperleg01.L/.R` + 0,05 m para cima (vertical, pose de descanso). Assim
   `coxaX` = [±meia-largura, −0,05, 0]. Meça `coluna` a partir desse ponto novo.
   Gere os dois JSON de novo.
2. Nos scripts de animação (para a 007f), anote em comentário: o `root` do rig
   NÃO fica no ponto `quadril`; posicione a cabeça do `root` em
   `quadril_core + R_bacia · (cabeça_root − quadril_humano)` (medidos em repouso).

## Alvos no MUNDO usam IK no corpo

Na 007e todos os braços copiam as direções do padrão. Mantenha isso só para
alvos `referencial: tronco`. Para alvos no `mundo` (barra no chão, barra no
peito, remada…), o que importa é a posição absoluta: rode o `BracoIK` no
corpo para o MESMO ponto do mundo que o padrão usa (como era antes da 007e).

## Pé no chão

Se no movimento aprovado (`D`) um pé está apoiado (menor y de calcanhar/ponta
≤ 0,01) e no corpo ele ficou fora (acima de 0,01 ou abaixo de −0,01), corrija
a perna com IK de 2 ossos (quadril fixo; joelho do lado do joelho de `D`) para o
tornozelo ir à posição do tornozelo de `D`. Reaproveite a matemática do
`BracoIK` (generalize se precisar, sem mudar o resultado dos braços).

Testes novos para o pé no chão e para alvo no mundo com o corpo diferente.
Todos os antigos passando. Arquivos ≤ ~200 linhas.
Entrega: `tarefas/007e2-relatorio.md`.
