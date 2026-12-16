# Tarefa 007e3 — Recalibrar o tronco a partir do ponto novo do quadril

Na 007e2 o `quadril` passou a ser o meio das articulações do quadril + 0,05 m
(correto). Mas a busca da 007e calibrou a altura do tronco (0,49 m) a partir do
ponto ANTIGO (cabeça do `root`). Medindo do ponto novo, quadril→linha dos ombros
ficou **0,441 (mulher)** e **0,424 (homem)** — falta 5–7 cm, e é por isso que o
terra, a remada e o supino ainda dobram o braço.

1. Na busca de pesos, meça quadril→ombros a partir do ponto NOVO (o mesmo de
   `medir_proporcoes.py`) e busque de novo os pesos (todos, porque a escala
   para 1,75 m muda tudo): braço 0,29 / antebraço 0,26 / coxa 0,42 / canela 0,40 /
   quadril→ombros **0,49** (componente vertical), tolerância ±0,01.
   Se o `torso-scale-vert` bater em 1 sem chegar, use também
   `neck/measure-neck-height-decr` (pescoço mais curto) e anote.
2. Gere os dois corpos, OLHE `renderizar_parado.py` (o tronco não pode ficar
   esquisito; diga sua opinião), rode `medir_proporcoes.py` nos dois.
3. Apague `Core/Tests/TreinoCoreTests/DiagnosticoPeTests.swift` se ainda existir
   não dá (rm negado): esvazie-o para só ter o `import XCTest`.
4. `ferramentas/testar.sh` passando.

Entrega: `tarefas/007e3-relatorio.md` com pesos e medidas finais.
