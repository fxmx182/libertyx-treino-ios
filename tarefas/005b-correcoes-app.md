# Tarefa 005b — Correções do app achadas na auditoria

A revisão da 005 achou erros que quebram a compilação ou o desenho. Corrija
todos. Depois releia cada arquivo do `App/` de novo, linha por linha.

## Quebra a compilação

1. `TreinoApp.swift`: `Tab("...", systemImage:) { }` só existe no **iOS 18**;
   o alvo é iOS 17. Use `TabView { Tela().tabItem { Label("Treinar", systemImage: "...") } ... }`.

## Quebra o CI

2. `ios.yml`: com `-derivedDataPath build` o app sai em
   `build/Build/Products/Release-iphoneos/LibertyXTreino.app` (não
   `build/Release-iphoneos/...`). Corrija nos passos de assinar e empacotar,
   e acrescente antes de assinar: `test -d "$APP" || { echo "::error::App não encontrado em $APP"; exit 1; }`.
3. Na anotação de erros, troque também `%` por `%25` e `\r` por `%0D`
   ANTES de juntar com `%0A`, e limite o texto a 6000 caracteres.

## Avatar desenhado errado

4. **Cápsulas sem comprimento**: o segmento é criado com `height: 0.02` e
   nunca cresce — braços e pernas viram bolinhas. A cada quadro, em
   `orientarEntre`, ajuste `(no.geometry as? SCNCapsule)?.height =
   max(comprimento + 2 * capRadius, 2 * capRadius)` (não use `scale`, que
   deforma as pontas).
5. **Quaternion zero**: `simd_quatf()` sem argumentos é (0,0,0,0), não a
   identidade. Use `simd_quatf(angle: 0, axis: SIMD3<Float>(0, 1, 0))`.
6. **Tronco de palito**: hoje só a lombar tem volume. Acrescente um nó
   "tronco" (`SCNCapsule` ou `SCNBox` com cantos arredondados, chanfro 0,06)
   que vai do meio de `coxaE`/`coxaD` até o meio de `ombroE`/`ombroD`,
   largura = distância entre os ombros + 0,06, profundidade 0,20,
   orientado a cada quadro: eixo Y = de baixo para cima do tronco, eixo X =
   de `ombroD` para `ombroE`. Mesma cor do corpo, pintado se `peito`,
   `costas` ou `abdomen` forem músculos trabalhados (primário/secundário).
   Ombro→cotovelo e coxa→joelho com raio 0,06; cotovelo→punho 0,045;
   joelho→tornozelo 0,05. Esferas das juntas com o mesmo raio da cápsula
   mais grossa que chega nelas (para não aparecer degrau).
7. **Halter atravessado**: a pegada do halter tem de atravessar a palma,
   PERPENDICULAR ao antebraço (hoje está alinhada com ele, como um bastão).
   Eixo do halter = componente de X do mundo `(1,0,0)` perpendicular ao
   antebraço (punho→mão), normalizada; se ficar ≈ 0, use Z.
8. **Banco dentro do corpo**: convenção nova, escreva-a em comentário no
   `ObjetoCena` do Core: para `banco`, `posicao` é o CENTRO DO TAMPO (em
   cima). No app a caixa vai de y = 0 até `posicao.y` (altura =
   `posicao.y`, ou `tamanho.y` se vier), centrada em x/z da `posicao`. No
   `supino-reto.json`, ajuste a `posicao` do banco para y 0,45 (tampo) e
   confira na prévia (`previa.py` tem de usar a mesma convenção: tampo em
   `posicao.y`, pés até o chão). Rode `ferramentas/previa.sh` no supino e olhe.
9. **Câmera**: defina `view.pointOfView = camera` no `makeUIView`. Depois
   que o usuário gira com o dedo, o botão Frente/Lado tem de voltar a
   funcionar: em `posicionarCamera()`, use `scnView.pointOfView` (guarde
   uma referência fraca ao `SCNView` no coordenador) e reposicione o
   `pointOfView` atual, e anime a troca com `SCNTransaction`
   (0,4 s).
10. Iluminação PBR sem ambiente fica escura: ponha
    `cena.lightingEnvironment.contents = UIColor(white: 0.6, alpha: 1)` e
    `lightingEnvironment.intensity = 1.2`.

## Limpeza

11. `Core/Tests/TreinoCoreTests/ScratchTmp.swift` será apagado pela
    auditoria; não recrie.

`ferramentas/testar.sh` tem de passar. Entrega: `tarefas/005b-relatorio.md`.
