# Tarefa 020 — Catálogo completo, parte 2 (pernas, glúteos, panturrilhas, abdômen, cardio)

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
Pernas:
- leg-press-horizontal — Leg press horizontal
- leg-press-unilateral — Leg press unilateral
- agachamento-halteres — Agachamento com halteres
- agachamento-pendulo — Agachamento no pêndulo (máquina)
- agachamento-sissy — Agachamento sissy
- agachamento-pistol — Agachamento unilateral (pistol)
- agachamento-lateral — Agachamento lateral (cossack)
- afundo-smith — Afundo no Smith
- extensora-unilateral — Cadeira extensora unilateral
- flexora-unilateral — Mesa flexora unilateral
- stiff-halteres — Stiff com halteres
- nordic-curl — Flexão nórdica (nordic curl)
- cadeirinha-isometrica — Cadeirinha na parede (isometria) — tipo tempo
- salto-caixote — Salto no caixote
Glúteos:
- hip-thrust-maquina — Elevação pélvica na máquina
- hip-thrust-unilateral — Elevação pélvica unilateral
- gluteo-maquina — Glúteo na máquina (coice)
- abducao-polia — Abdução de quadril em pé na polia
- caminhada-lateral-elastico — Caminhada lateral com elástico
- abducao-elastico — Abdução sentada com elástico
- extensao-quadril-banco — Extensão de quadril no banco (reverse hyper)
- frog-pump — Ponte de glúteo com pés juntos (frog pump)
Panturrilhas:
- panturrilha-smith — Panturrilha em pé no Smith
- panturrilha-burrinho — Panturrilha burrinho (donkey)
- panturrilha-hack — Panturrilha no hack
- tibial-anterior — Elevação do tibial (ponta dos pés para cima)
Abdômen:
- abdominal-maquina — Abdominal na máquina
- flexao-lateral-halter — Flexão lateral com halter
- elevacao-pernas-deitado — Elevação de pernas deitado
- elevacao-joelhos-paralela — Elevação de joelhos na paralela
- abdominal-canivete — Abdominal canivete (V-up)
- hollow-hold — Hollow hold (canoa) — tipo tempo
- prancha-toque-ombro — Prancha com toque no ombro
- pallof-press — Pallof press na polia
- lenhador-polia — Lenhador na polia (woodchopper)
- abdominal-declinado — Abdominal no banco declinado
- abdominal-remador — Abdominal remador
Cardio e corpo inteiro (estes ids TAMBÉM entram em
`GrupoDoApp.idsDeCorpoInteiro` no Core):
- pular-corda — Pular corda — tipo tempo
- remo-ergometro — Remo ergômetro — tipo tempo
- bicicleta-ergometrica — Bicicleta ergométrica — tipo tempo
- esteira — Esteira (caminhada ou corrida) — tipo tempo
- eliptico — Elíptico — tipo tempo
- escada — Simulador de escada — tipo tempo
- thruster — Thruster (agachamento com desenvolvimento)
- power-clean — Arremesso de força (power clean)
- wall-ball — Wall ball
- empurrar-treno — Empurrar o trenó — tipo tempo

Ajuste os testes do Core que contam o "Corpo inteiro" se for o caso (sem
enfraquecer). `ferramentas/testar.sh` passando.
Entrega: `tarefas/020-relatorio.md` (curto).
