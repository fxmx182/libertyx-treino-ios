# Tarefa 005 — App iOS: biblioteca de exercícios com o avatar 3D, e CI

Depende das tarefas 001–004. Aqui nasce o app. Ele só compila no CI do macOS
(GitHub Actions), então: código simples, APIs estáveis do iOS 17, nada de
recurso beta. Toda lógica que der fica no `Core` (testável aqui).

## 1. Core: destaque de músculos — `Core/Sources/TreinoCore/Avatar/Destaque.swift`

```swift
public extension GrupoMuscular {
    /// Segmentos do avatar pintados quando este músculo é trabalhado.
    var segmentos: [(Ponto, Ponto)] { get }
}
public func segmentosDestacados(primarios: [GrupoMuscular], secundarios: [GrupoMuscular]) -> (primarios: Set<String>, secundarios: Set<String>)
```
Chave de segmento = `"\(pai.rawValue)-\(filho.rawValue)"` (como em
`Esqueleto.segmentos`). Um segmento primário nunca aparece também em
secundários. Mapeamento (os dois lados):
peito → peito-ombro; costas → coluna-peito e peito-ombro; ombros → ombro-cotovelo;
biceps e triceps → ombro-cotovelo; antebraco → cotovelo-punho;
abdomen, obliquos, lombar → quadril-coluna e coluna-peito; trapezio → peito-pescoco;
quadriceps, posteriores, adutores, abdutores → coxa-joelho; gluteos → quadril-coxa;
panturrilhas → joelho-tornozelo. Testes em `DestaqueTests.swift`.

## 2. Projeto Xcode por XcodeGen — `project.yml` na raiz

- `name: LibertyXTreino`, iOS 17.0, Swift 5.9, `bundleIdPrefix: com.mauricio`.
- Pacote local `TreinoCore` (`path: Core`), produto `TreinoCore` no alvo.
- Alvo `LibertyXTreino` (application, iOS): `sources: App/Sources`,
  recursos `App/Resources` e a pasta `Dados/exercicios` como **pasta de
  referência** (`type: folder`, para chegar ao app como `exercicios/` no bundle).
- `PRODUCT_BUNDLE_IDENTIFIER: com.mauricio.libertyx.treino`,
  `PRODUCT_NAME: LibertyXTreino`, `INFOPLIST_FILE: App/Info.plist`,
  `TARGETED_DEVICE_FAMILY: "1,2"`, `GENERATE_INFOPLIST_FILE: NO`.
- Sem entitlements.
- `App/Info.plist`: nome exibido "LibertyX Treino", versão 0.1 (1), chave
  `LibertyXTreinoBuild` = "dev" (o CI carimba o commit nela), launch screen
  vazia (`UILaunchScreen` dict vazio), orientações retrato e paisagem.

## 3. App — `App/Sources/`

- `TreinoApp.swift`: `@main`, `TabView` com 4 abas e SF Symbols:
  **Treinar** (`figure.strengthtraining.traditional`), **Exercícios**
  (`list.bullet.rectangle`), **Histórico** (`clock.arrow.circlepath`),
  **Ajustes** (`gearshape`). Só Exercícios e Ajustes funcionam agora; as
  outras mostram `ContentUnavailableView` "Em breve".
- `CatalogoStore.swift`: `@Observable` (Observation) que carrega o
  `Catalogo` da pasta `exercicios` do bundle uma vez; se falhar, guarda a
  mensagem de erro para mostrar na tela.
- `ListaExerciciosView.swift`: `NavigationStack`, `.searchable` (usa
  `Catalogo.buscar`), filtro por grupo muscular em chips roláveis no topo, e
  cada linha com nome, músculos primários e equipamentos.
- `DetalheExercicioView.swift`: no topo o `AvatarView` (altura ~45% da
  tela), embaixo controles: tocar/pausar, velocidade 0,5× / 1×, e botão
  "Frente / Lado" que gira a câmera. Depois as seções: Músculos (primários
  destacados, secundários em tom mais fraco), Execução (lista numerada),
  Dicas, Erros comuns, Respiração.
- `AvatarView.swift` (SceneKit, `UIViewRepresentable` com `SCNView`):
  - Cria um nó por `Ponto` (esfera r 0,045; `cabeca` esfera r 0,11 com um
    nariz pequeno para indicar a frente) e um nó por segmento (`SCNCapsule`
    r 0,055 nas pernas, 0,045 nos braços, 0,09 no tronco), orientado entre os
    dois pontos a cada quadro.
  - Objetos: barra = cilindro de 1,8 m, r 0,014, com anilhas (discos r 0,22)
    nas pontas, centrada no meio das duas mãos e alinhada com elas; halter =
    cilindro curto com 2 discos pequenos na mão; banco = caixa
    (largura 0,30 × altura 0,45 × comprimento 1,20, ou o `tamanho` do JSON) na
    `posicao`; barra fixa = cilindro horizontal de 1,2 m; kettlebell = esfera
    com alça; puxador = barra curta.
  - Cores: corpo cinza-azulado neutro; segmentos primários em laranja forte,
    secundários em laranja claro (usa `segmentosDestacados`). Material
    `physicallyBased`, luz ambiente + direcional com sombra, chão `SCNFloor`
    com reflexo leve. Fundo que funciona no modo claro e escuro.
  - Animação: `SCNSceneRendererDelegate.renderer(_:updateAtTime:)` calcula
    `animacao.posicoes(em: tempo * velocidade)` e reposiciona os nós (pausado
    = tempo congelado). Câmera olhando para o centro do corpo, enquadrando
    tudo (inclusive barra fixa e banco); `allowsCameraControl = true` para o
    usuário girar com o dedo.
- `AjustesView.swift`: versão e o carimbo `LibertyXTreinoBuild` do Info.plist,
  e unidade kg/lb (só a escolha salva em `@AppStorage`; ainda sem efeito).

## 4. CI — `.github/workflows/ios.yml`

Dois jobs, em `push` para `main` e `workflow_dispatch`:

a) `core` (`runs-on: ubuntu-latest`, container `swift:latest`):
   `cd Core && swift test`.

b) `ios` (`runs-on: xcode-27`, `needs: core`, timeout 30 min,
   `permissions: contents: write`):
   1. `actions/checkout@v4`
   2. `sudo xcode-select -s /Applications/Xcode_27.1.app`
   3. `brew install xcodegen` e `xcodegen generate`
   4. carimbo: `/usr/libexec/PlistBuddy -c "Set :LibertyXTreinoBuild ${GITHUB_SHA:0:7}" App/Info.plist`
   5. `xcodebuild -project LibertyXTreino.xcodeproj -scheme LibertyXTreino
      -configuration Release -sdk iphoneos -derivedDataPath build
      CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO
      build 2>&1 | tee build.log` (com `set -o pipefail`)
   6. assinar ad-hoc DEPOIS: `codesign --force --sign - --timestamp=none` no
      `.app` (sem isso o iOS recusa o app ao abrir)
   7. se falhar (`if: failure()`): script Python que junta as linhas com
      `error:` do `build.log` e imprime UMA anotação
      `::error title=Erros de compilação (N)::...` com `\n` trocado por `%0A`
      (as anotações de um repositório público dão para ler sem login)
   8. empacotar `Payload/LibertyXTreino.app` em `LibertyXTreino.ipa` e
      publicar no release `latest` (apagar e recriar o release com `gh
      release`, `GH_TOKEN: ${{ github.token }}`).

## 5. Conferência local

Você não tem como compilar o app aqui. Então: releia cada arquivo Swift do
`App/` procurando erro de tipo, `import` faltando, API que não existe no iOS
17, e nomes do Core escritos diferente do que existe em `Core/Sources`
(confira com grep). `ferramentas/testar.sh` tem de passar.

## Entrega

`tarefas/005-relatorio.md` como manda o CLAUDE.md.
