# Tarefa 005c — Três bugs que sobraram (pequenos)

A 005b corrigiu os 11 itens. A revisão achou 3 bugs novos. Só isto:

1. `AvatarObjetos.banco`: `SCNVector3(Float(posicao.x), altura / 2, Float(posicao.z))`
   mistura Float com Double (`altura` é Double) — no iOS o `SCNVector3` não
   aceita tipos misturados: ERRO DE COMPILAÇÃO. Converta tudo para `Float`
   (ex.: `Float(altura / 2)`). Procure outros `SCNVector3(`/`SIMD3<Float>(`
   com tipos misturados em `App/Sources` e corrija.
2. `AvatarGeometria.orientarTronco`: o parâmetro `x` é uma DIREÇÃO
   (`ombroE − ombroD`), mas o código faz `x − baixo` como se fosse um ponto.
   Use `x` direto como direção do eixo X.
3. `AvatarTronco.orientar`: a POSIÇÃO do nó do tronco nunca é definida (ele
   fica parado na origem, no chão). Coloque `no.position` no meio entre
   `meioCoxas` e `meioOmbros` a cada quadro.

`ferramentas/testar.sh` tem de passar. Entrega: `tarefas/005c-relatorio.md`.
