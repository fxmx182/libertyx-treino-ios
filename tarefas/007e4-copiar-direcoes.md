# Tarefa 007e4 — Todos os braços copiam as direções aprovadas

Com o tronco recalibrado (007e3), a auditoria mediu: mulher 7/8, homem 6/8. O que
falha agora é o IK no MUNDO da 007e2: o ombro do homem fica 7 cm à frente, então
para alcançar o mesmo ponto o braço dobra (supino em cima 134°, terra embaixo 148°).

Mude: alvos no `mundo` voltam a COPIAR AS DIREÇÕES do movimento aprovado (como
os alvos de `tronco` na 007e). Ou seja, nenhum braço roda IK no corpo; todos
reconstroem cotovelo/punho/mão com as direções de `D` e os comprimentos do corpo.
Mantenha a correção do pé no chão (IK da perna) da 007e2.

Ajuste/remova os testes da 007e2 que exigiam IK no mundo (troque por: com alvo
no mundo, o ângulo do cotovelo do corpo = o do padrão ±0,5°). Apague o conteúdo
de `DiagnosticoPeTests.swift` se ainda tiver algo além do import.
`ferramentas/testar.sh` passando. Entrega: `tarefas/007e4-relatorio.md` (curto).
