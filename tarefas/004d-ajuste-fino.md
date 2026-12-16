# Tarefa 004d — Ajuste fino de 4 exercícios

A 004c foi aprovada no Core (todos os testes, inclusive os da auditoria,
passam). Aprovados: barra-fixa, desenvolvimento-halteres, elevacao-lateral,
rosca-direta. Faltam ajustes pequenos em 4. NÃO mexa no Core nem nos 4 aprovados.

Dica geral: alvo um pouco ALÉM do alcance (uns 3–5 cm) = braço totalmente
estendido apontando para ele. Use isso sempre que o braço tem de ficar reto.

- **agachamento-livre** (barra nas COSTAS, não na frente): hoje o alvo está no
  mundo em z 0.06 e a barra fica 9 cm NA FRENTE do pescoço (isso é agachamento
  frontal). Use alvo no referencial `tronco` `[0.42, 0.17, -0.08]` em todos os
  quadros (barra no trapézio, atrás do pescoço, acompanhando o tronco) e, para
  a barra ficar sobre o meio do pé (z ≈ 0.06), use dobradiça pequena no alto
  (~10–15) e maior no fundo (~35–45). Mantenha coxa paralela no fundo e
  calcanhares no chão.
- **remada-curvada**: embaixo os braços não estendem. Embaixo, ponha o alvo
  na vertical abaixo do ombro e um pouco além do alcance (braço reto pendurado).
- **levantamento-terra**: em t=0 o cotovelo fica a 166° (tem de ser ≥ 170).
  A barra tem de continuar começando em y 0.22; ajuste o corpo (um pouco
  menos de joelho/dobradiça, quadril um pouco mais alto) para o ombro ficar a
  ~0,64 m da mão no início.
- **supino-reto**: em cima a barra fica 12 cm na direção dos pés em relação aos
  ombros. O trajeto certo é levemente diagonal: embaixo na linha do peito (como
  está), em cima exatamente sobre os ombros (mova o alvo de cima ~0,12 m na
  direção da cabeça).

Prévia de cada um, OLHE, descreva o que mostra. `ferramentas/testar.sh` passa.

## Entrega
`tarefas/004d-relatorio.md`.

## Acréscimo da auditoria (barra-fixa e prévia)

- **barra-fixa** (estava aprovada nos números, mas a imagem mostrou erro):
  no alto, os COTOVELOS sobem acima da barra e o punho fica acima da mão
  (braço levantado a 180° e cotovelo dobrado para baixo, pose impossível
  pendurado). Certo: as mãos seguram a barra por cima e o corpo sobe ATÉ
  ela; os cotovelos ficam sempre abaixo da barra, apontando para baixo e
  para fora; o punho fica sempre abaixo da mão. Embaixo, ombro com flexão
  ~170–180 e abdução ~15–25 (braços quase retos); no alto, ombro com
  flexão bem menor (~30–60) e abdução ~40–60, cotovelo ~130–150, tronco
  levemente para trás. Confira na prévia de FRENTE: os braços formam um "W"
  no alto, com os cotovelos abaixo das mãos.
- **prévia** (`ferramentas/previa.py`): a `barraFixa` é horizontal no eixo X
  (de um lado ao outro do corpo), 1,2 m. Na vista de LADO ela aparece como um
  círculo pequeno (ponto); na de FRENTE, como uma linha. Hoje está invertido.
