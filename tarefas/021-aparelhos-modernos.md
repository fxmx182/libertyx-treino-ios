# Tarefa 021 — Exercícios em aparelhos modernos

Crie um JSON por exercício em `Dados/exercicios/<id>.json`, no MESMO formato
de `Dados/exercicios/crucifixo-maquina.json` (leia ele, `esteira.json` e
`remada-maquina.json` antes): `id`, `nome`, `musculosPrimarios`,
`musculosSecundarios`, `equipamentos`, `nivel` (iniciante|intermediario|avancado),
`execucao` (4–6 passos), `dicas` (3), `errosComuns` (3), `respiracao`,
`seriesPadrao`, `repeticoes` e, só para cardio, `"tipo": "tempo"` com
repetições em segundos (copie o jeito de `esteira.json`).
Valores permitidos:
- músculos: peito, costas, ombros, biceps, triceps, antebraco, abdomen,
  obliquos, lombar, trapezio, quadriceps, posteriores, gluteos, panturrilhas,
  adutores, abdutores
- equipamentos: barra, halter, maquina (Smith também é maquina), polia,
  pesoCorporal, kettlebell, elastico, barraFixa, banco
O PRIMEIRO músculo primário decide o cartão do grupo no app: use o que está
indicado abaixo entre colchetes. Textos em pt-BR COM acento, frases simples,
corretas e seguras (é orientação de academia de verdade; leia cada frase de
novo antes de gravar). Um arquivo por Write. Não altere os que já existem.

## Exercícios (id — nome [primeiro músculo primário])
- crucifixo-em-pe-maquina — Crucifixo em pé na máquina (standing fly) [peito]
  Máquina em pé com duas alavancas/braços articulados; abre e fecha os braços
  na frente do peito, cotovelos levemente flexionados.
- crucifixo-inverso-em-pe-maquina — Crucifixo inverso em pé na máquina [ombros]
  A mesma máquina do standing fly, de frente para ela, abrindo os braços para
  trás (deltoide posterior).
- supino-declinado-maquina — Supino declinado na máquina [peito]
- supino-articulado — Supino articulado com anilhas (convergente) [peito]
  Máquina articulada carregada com anilhas, cada braço independente.
- pullover-maquina — Pullover na máquina [costas]
- remada-cavalinho-apoiada — Remada cavalinho com apoio no peito (máquina) [costas]
- extensao-lombar-maquina — Extensão lombar na máquina (sentado) [lombar]
- rosca-bayesiana — Rosca bayesiana na polia (de costas para a polia) [biceps]
- rosca-polia-alta — Rosca na polia alta (os dois braços abertos) [biceps]
- triceps-mergulho-maquina — Tríceps mergulho sentado na máquina [triceps]
- agachamento-cinto — Agachamento com cinto (belt squat) [quadriceps]
- hack-invertido — Agachamento hack invertido (de frente para a máquina) [gluteos]
- abducao-em-pe-maquina — Abdução de quadril em pé na máquina multi-quadril [abdutores]
- pull-through-polia — Pull through na polia (entre as pernas) [gluteos]
- glute-ham-raise — Flexão de joelhos no banco GHD (glute-ham raise) [posteriores]
- elevacao-pelvica-smith — Elevação pélvica no Smith [gluteos]
- rotacao-tronco-maquina — Rotação de tronco na máquina [obliquos]
- bicicleta-de-ar — Bicicleta de ar (air bike) [quadriceps] — cardio, tipo tempo
- esqui-ergometro — Esqui ergômetro (SkiErg) [costas] — cardio, tipo tempo

Os dois de cardio (`bicicleta-de-ar`, `esqui-ergometro`) entram também em
`GrupoDoApp.idsDeCorpoInteiro` (Core/Sources/TreinoCore/Catalogo/GrupoDoApp.swift);
atualize o teste que conta essa lista (15 → 17).

No fim rode `ferramentas/acentuar.py` (corrija com `--gravar` o que for falta
de acento) e `ferramentas/testar.sh`, que tem de passar.
Entrega: `tarefas/021-relatorio.md` (curto).
