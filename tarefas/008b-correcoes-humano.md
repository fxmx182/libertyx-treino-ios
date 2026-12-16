# Tarefa 008b — Correções do humano no app (revisão da auditoria)

A 008 está boa no geral (Core: 173 testes ok). A revisão achou:

1. **Não compila** — `MatrizDoCore.local`: não existe `simd_quatf(Float, Float, Float, Float)`
   sem rótulos, nem `simd_matrix(simd_quatf)`. Use
   `simd_quatf(ix: Float(q.x), iy: Float(q.y), iz: Float(q.z), r: Float(q.w))`
   e `simd_float4x4(quaternion)`; depois ponha a translação na `columns.3`.
   (A ordem w,x,y,z do JSON/Quaternio está certa; só a construção do simd.)
2. **Carga repetida** — `HumanoView.body` chama `SCNScene(named:)` (8 MB) e
   decodifica o JSON a CADA avaliação do `body` (todo toque em Pausar/velocidade).
   Carregue UMA vez: `@State` com o par (cena, animação) preenchido em `.task`
   (mostre `ProgressView` enquanto carrega; aviso se falhar). Com `.id(corpo)` a
   troca de corpo recria a vista, então a carga refaz sozinha.
3. **Mão atrasada** — `HumanoObjetos.posicaoDaMao` usa `presentation`; dentro de
   `renderer(_:updateAtTime:)` o `presentation` ainda é o quadro anterior. Use
   `no.simdWorldTransform` (modelo), que já tem a pose recém-aplicada.
4. **Punho pelo JSON** — ache os nós de `wrist.L`/`wrist.R` pelo `id` que está no
   JSON (`ossos` com `nome == "wrist.L"`), em vez de montar o id na mão.
5. **Textos do app em pt-BR com acento** (regra 5): "Avatar indisponível …
   falta o modelo ou a animação." etc. Revise TODAS as strings visíveis em
   `App/Sources` (comentários e `print` podem ficar sem acento).
6. Releia `HumanoCena`, `HumanoObjetos`, `HumanoView`, `MatrizDoCore` e
   `AvatarObjetos` procurando outros erros de compilação (tipos Float/Double/
   CGFloat misturados, `SCNVector3` com `Double`, inits inexistentes).

`ferramentas/testar.sh` passando. Entrega: `tarefas/008b-relatorio.md` (curto).
