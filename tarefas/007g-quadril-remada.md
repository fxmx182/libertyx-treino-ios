# Tarefa 007g — Ponto do quadril (4 cm) e remada corrigida

Sua 007f achou a causa do tronco fora (relatório): o Core põe o `quadril` 5 cm
acima das articulações, mas a base da coluna do rig (cabeça de `spine05`) fica
só ~1,1 cm acima. Decisão da auditoria: **o Core segue o rig**.

1. `medir_proporcoes.py`: `quadril` = ponto médio das cabeças de
   `upperleg01.L/.R` + (0, h, 0), com h = altura da cabeça de `spine05` acima
   desse ponto médio (meça; z = 0). Então `coxaX` = [±meia-largura, −h, 0] e
   `coluna` é medida a partir desse ponto. Gere os dois JSON.
   Nos scripts de animação, o `root` continua posicionado pela relação medida em
   repouso (adendo da 007f).
2. **Remada** (`Dados/exercicios/remada-curvada.json`), o exercício estava errado
   (a auditoria errou no critério): no alto a barra tem de encostar na BARRIGA,
   com os cotovelos subindo além das costas. Mude só os alvos:
   - quadro t=0.45: `maoE.posicao` = **[0.22, 0.92, 0.10]**;
   - nos 3 quadros, `maoE.cotovelo` = **[0.5, -0.3, -0.8]**.
   (Calibrado pela auditoria: barra a ≤10 cm da barriga, cotovelo 72°, cotovelo
   5 cm acima do ombro, nos 3 corpos.)
3. Rode `ferramentas/testar.sh`, depois `quadros.sh` + `animar.py` +
   `renderizar_animacao.py` + `conferencia.py` dos **8 exercícios nos 2 sexos**,
   e olhe a remada, o supino e a barra fixa.
4. No relatório: a tabela de conferência (tronco, banco, anilhas, contatos).

Não refatore o que já funciona. Entrega: `tarefas/007g-relatorio.md`.
