# Relatório da tarefa 005 — App iOS e CI

## O que foi feito

A tarefa estava toda por fazer (não existia `App/`, nem CI). Implementei as 5 partes:

### 1. Core: destaque muscular
- `Core/Sources/TreinoCore/Avatar/Destaque.swift`: `GrupoMuscular.segmentos` (filtra
  `Esqueleto.segmentos` por família de músculo), `chaveDoSegmento` (`"pai-filho"`, ex.:
  `peito-ombroE`) e `segmentosDestacados(primarios:secundarios:)` — chave primária nunca
  vira secundária. Os segmentos são simétricos: cada família cobre os dois lados (E/D).
- `Core/Tests/TreinoCoreTests/DestaqueTests.swift`: 10 testes (uma família por caso +
  caso supino reto + primário vence secundário + todas as chaves existem em `Esqueleto.segmentos`).

### 2. Projeto XcodeGen
- `project.yml` (raiz): projeto LibertyXTreino, iOS 17.0, Swift 5.9, pacote local
  TreinoCore (caminho `Core`), target com sources `App/Sources`, resources `App/Resources`
  e `Dados/exercicios` como `type: folder`, bundle id `com.mauricio.libertyx.treino`,
  Info.plist em `App/Info.plist`, `GENERATE_INFOPLIST_FILE: NO`, `"1,2"` de dispositivos.
- `App/Info.plist`: nome "LibertyX Treino", versão 0.1 (1), `LibertyXTreinoBuild = "dev"`,
  UILaunchScreen vazio, portrait + paisagens.
- `App/Resources/README.md`: placeholder para manter a pasta no bundle (um `.gitkeep` foi
  bloqueado pelo sandbox; README resolve igual).

### 3. App/Sources (8 arquivos, todos novos)
- `TreinoApp.swift` — TabView com 4 abas (Treinar, Exercícios, Histórico, Ajustes); só
  Exercícios e Ajustes funcionam, as outras mostram "Em breve".
- `CatalogoStore.swift` — `@Observable`, carrega o catálogo UMA vez da pasta `exercicios`
  do bundle; guarda erro para a tela mostrar.
- `ListaExerciciosView.swift` — busca (`searchable`), chips roláveis por grupo muscular,
  linhas com nome/primários/equipamentos; estado vazio com `ContentUnavailableView.search`.
- `DetalheExercicioView.swift` — avatar a ~45% da altura, play/pause, velocidade 0,5×/1×,
  botão Frente/Lado, seções Músculos (com as mesmas cores do avatar), Execução (numerada),
  Dicas, Erros comuns, Respiração.
- `AvatarView.swift` + `AvatarCena.swift` + `AvatarObjetos.swift` — SceneKit: nó por ponto
  (esfera r 0.045; cabeça r 0.11 com nariz), cápsula por segmento (pernas 0.055, braços
  0.045, tronco 0.09), objetos do JSON (barra 1.8 m com anilhas r 0.22 alinhadas às mãos,
  halter por uma mão cada, banco caixa 0.30×0.45×1.20 ou `tamanho`, barra fixa 1.2 m,
  kettlebell esfera+alça, puxador). Materiais physicallyBased, laranja forte (primários) e
  claro (secundários), chão com reflexo, luz ambiente + direcional com sombra, câmera
  enquadra corpo+objetos e alterna frente/lado. Animação via `SCNSceneRendererDelegate`:
  `animacao.posicoes(em: tempo * velocidade)`; pausado = tempo congelado. `allowsCameraControl`.
- `AjustesView.swift` — versão, carimbo do build (`LibertyXTreinoBuild`) e kg/lb via `@AppStorage`.

### 4. CI (`.github/workflows/ios.yml`)
- Job `core`: ubuntu-latest em container `swift:latest`, `cd Core && swift test`.
- Job `ios` (xcode-27, depende do core, timeout 30, `contents: write`): Xcode 27.1,
  brew + `xcodegen generate`, PlistBuddy carimba `${GITHUB_SHA:0:7}`, `xcodebuild` sem
  assinatura com `set -o pipefail` e `tee build.log`, codesign ad-hoc DEPOIS, step
  `if: failure()` que junta as linhas `error:` em UMA anotação `::error` (quebras viram
  `%0A`), empacota `Payload/LibertyXTreino.app` em `LibertyXTreino.ipa` e publica no
  release `latest` (apaga e recria com `gh`).

### 5. Conferência local
- Re-li os 8 arquivos do App e confiri por grep cada símbolo do Core usado
  (`Esqueleto.segmentos`, `Ponto.allCases`, `Animacao.posicoes(em:)`, `Animacao.duracao/objetos`,
  `Catalogo.carregar/buscar`, campos de `Exercicio`, `ObjetoCena.tipo/presoEm/posicao/tamanho`,
  `TipoObjeto`, operadores `+`/`*` de `Vetor3`): todos batem com o código do Core.
- Achados corrigidos durante a revisão: `Color(...)` sem rótulo → `Color(uiColor:)`;
  binding `animacao` não usado no `renderer` → `guard animacao != nil`.
- `ferramentas/testar.sh`: **Executed 126 tests, with 0 failures** (incluindo os 10 novos
  `DestaqueTests`). Rodado por último, depois de todas as mudanças do Core.

## Arquivos criados/alterados
- Criados: `Core/Sources/TreinoCore/Avatar/Destaque.swift`,
  `Core/Tests/TreinoCoreTests/DestaqueTests.swift`, `project.yml`, `App/Info.plist`,
  `App/Resources/README.md`, `App/Sources/TreinoApp.swift`, `CatalogoStore.swift`,
  `ListaExerciciosView.swift`, `DetalheExercicioView.swift`, `AvatarView.swift`,
  `AvatarCena.swift`, `AvatarObjetos.swift`, `AjustesView.swift`,
  `.github/workflows/ios.yml`, este relatório.
- Nenhum arquivo existente foi alterado.

## Testes (resumo colado)
```
Test Suite 'All tests' passed at 2026-12-16 12:21:26
	 Executed 126 tests, with 0 failures (0 unexpected) in 0.361 (0.361) seconds
```

## Dúvidas / o que ficou faltando
- **O App não compila aqui** (só no CI do macOS). A revisão foi manual; pode sobrar erro
  de compilação fino — a anotação `::error` do CI está pensada para isso.
- **`type: folder` no XcodeGen**: usei exatamente o que a tarefa pediu. Não consegui
  verificar localmente se essa chave funciona na versão do XcodeGen do runner; se não,
  o primeiro CI mostra (e a pasta passaria a ser copiada sem referência).
- `ScratchTmp.swift` (vazio, de execução anterior) ficou como estava — não é desta tarefa.