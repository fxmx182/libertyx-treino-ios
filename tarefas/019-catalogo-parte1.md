# Tarefa 019 — Catálogo completo, parte 1 (peito, costas, ombros, braços)

Crie um JSON por exercício em `Dados/exercicios/<id>.json`, no MESMO formato
de `Dados/exercicios/rosca-martelo.json` (leia ele e `prancha.json` antes):
`id`, `nome`, `musculosPrimarios`, `musculosSecundarios`, `equipamentos`,
`nivel` (iniciante|intermediario|avancado), `execucao` (4–6 passos),
`dicas` (3), `errosComuns` (3), `respiracao`, `seriesPadrao`, `repeticoes`
e, só para isométricos/cardio, `"tipo": "tempo"` com repetições em segundos.
Valores permitidos:
- músculos: peito, costas, ombros, biceps, triceps, antebraco, abdomen,
  obliquos, lombar, trapezio, quadriceps, posteriores, gluteos, panturrilhas,
  adutores, abdutores
- equipamentos: barra, halter, maquina (Smith também é maquina), polia,
  pesoCorporal, kettlebell, elastico, barraFixa, banco
O PRIMEIRO músculo primário decide o cartão do grupo no app — escolha com
cuidado. Textos em pt-BR COM acento, corretos e seguros (é orientação de
academia de verdade). Um arquivo por Write. Não altere os que já existem.
No fim rode `ferramentas/acentuar.py` (corrija com `--gravar` o que for
falta de acento) e `ferramentas/testar.sh`.

## Exercícios (id — nome)
Peito:
- supino-reto-halteres — Supino reto com halteres
- supino-declinado-halteres — Supino declinado com halteres
- supino-maquina — Supino na máquina (chest press)
- supino-inclinado-maquina — Supino inclinado na máquina
- supino-reto-smith — Supino reto no Smith
- supino-inclinado-smith — Supino inclinado no Smith
- crucifixo-inclinado-halteres — Crucifixo inclinado com halteres
- crossover-polia-media — Crossover na polia média
- pullover-halter — Pullover com halter
- flexao-joelhos — Flexão de braços com joelhos apoiados
Costas:
- remada-curvada-supinada — Remada curvada supinada
- remada-pendlay — Remada Pendlay
- remada-apoiada-banco — Remada com halteres apoiada no banco inclinado
- remada-baixa-unilateral — Remada baixa unilateral na polia
- remada-invertida — Remada invertida (australiana)
- puxada-maquina — Puxada na máquina articulada
- puxada-triangulo — Puxada com triângulo
- barra-fixa-assistida — Barra fixa assistida (graviton)
- pulldown-unilateral — Puxada unilateral na polia
- rack-pull — Levantamento terra parcial (rack pull)
Ombros:
- elevacao-lateral-maquina — Elevação lateral na máquina
- desenvolvimento-smith — Desenvolvimento no Smith
- elevacao-frontal-polia — Elevação frontal na polia
- elevacao-frontal-barra — Elevação frontal com barra
- crucifixo-inverso-polia — Crucifixo inverso na polia
- elevacao-lateral-inclinada — Elevação lateral deitada no banco inclinado
- remada-alta-barra — Remada alta com barra
- remada-alta-polia — Remada alta na polia
- landmine-press — Desenvolvimento unilateral na barra (landmine press)
- desenvolvimento-kettlebell — Desenvolvimento com kettlebell
Bíceps:
- rosca-barra-w — Rosca com barra W
- rosca-spider — Rosca spider (no banco inclinado)
- rosca-scott-halter — Rosca Scott unilateral com halter
- rosca-scott-maquina — Rosca Scott na máquina
- rosca-martelo-corda — Rosca martelo na polia com corda
- rosca-zottman — Rosca Zottman
- rosca-drag — Rosca drag (arrastada)
- rosca-polia-unilateral — Rosca unilateral na polia baixa
Tríceps:
- triceps-testa-halteres — Tríceps testa com halteres
- triceps-frances-barra — Tríceps francês com barra W
- triceps-polia-acima-cabeca — Tríceps na polia acima da cabeça (corda)
- triceps-polia-barra-v — Tríceps na polia com barra V
- triceps-maquina — Tríceps na máquina
- paralelas-maquina — Paralelas na máquina (mergulho assistido)
- flexao-diamante — Flexão diamante
- triceps-polia-inverso — Tríceps na polia com pegada invertida
Antebraço/trapézio:
- rolo-de-punho — Rolo de punho
- suspensao-barra — Suspensão na barra (dead hang) — tipo tempo
- encolhimento-polia — Encolhimento na polia

`ferramentas/testar.sh` passando. Entrega: `tarefas/019-relatorio.md` (curto).
