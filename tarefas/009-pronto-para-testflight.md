# Tarefa 009 — Pronto para o TestFlight

O app vai para o TestFlight. A Apple recusa o envio sem estas coisas:

## 1. Ícone do app
`App/Resources/Assets.xcassets/AppIcon.appiconset/` com UM PNG 1024×1024
(`icone-1024.png`), SEM transparência (canal alfa fora), quadrado cheio (o iOS
arredonda os cantos), e o `Contents.json`:
```json
{ "images" : [ { "filename" : "icone-1024.png", "idiom" : "universal", "platform" : "ios", "size" : "1024x1024" } ],
  "info" : { "author" : "xcode", "version" : 1 } }
```
mais `Assets.xcassets/Contents.json` (`{"info":{"author":"xcode","version":1}}`).

Desenho: família LibertyX — veja `externos/marca/icone-player.png` e
`externos/marca/icone-folder.png`: fundo marrom-escuro quase preto com leve
brilho radial no centro-alto, símbolo em OURO com degradê (claro no alto à
esquerda → âmbar embaixo à direita), traço grosso, simples, legível pequeno.
Para o Treino: um HALTER (ou anilha + barra) em ouro, nesse estilo. Faça no
Blender (`ferramentas/blender.sh`): câmera ortográfica 1024×1024, render
Eevee/Cycles, material metálico dourado; ou desenhe 2D. Script em
`ferramentas/icone.py`, que gera o PNG direto no appiconset (RGB, sem alfa).
Confira a imagem olhando (Read) e também reduzida a 120 px.

## 2. `project.yml` / `Info.plist`
- Recursos: inclua `App/Resources/Assets.xcassets`; em `settings.base`:
  `ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon`.
- `TARGETED_DEVICE_FAMILY: "1"` (só iPhone; iPad exige as 4 orientações).
- `Info.plist`: `ITSAppUsesNonExemptEncryption` = `false`;
  `CFBundleShortVersionString` = `$(MARKETING_VERSION)` e
  `CFBundleVersion` = `$(CURRENT_PROJECT_VERSION)`, com `MARKETING_VERSION: "0.1.0"`
  e `CURRENT_PROJECT_VERSION: "1"` no `project.yml` (o CI troca o número do build).

## 3. Erros do 1º build no CI
O Core passou; o App falhou com 6 erros (Xcode 27.1):
```
App/Sources/AvatarCena.swift:25:18: error: cannot assign to property: 'roughness' is a get-only property
App/Sources/AvatarCena.swift:25:30: error: cannot assign value of type 'Double' to type 'SCNMaterialProperty'
App/Sources/AvatarCena.swift:26:18: error: cannot assign to property: 'metalness' is a get-only property
App/Sources/AvatarCena.swift:26:30: error: cannot assign value of type 'Double' to type 'SCNMaterialProperty'
App/Sources/HumanoCena.swift:16:51: error: 'CoordenadorHumano' cannot be constructed because it has no accessible initializers
App/Sources/HumanoCena.swift:43:13: error: class 'CoordenadorHumano' has no initializers
```
- `roughness`/`metalness` são `SCNMaterialProperty`: use `.roughness.contents = 0.9`.
- `CoordenadorHumano` tem `private let animacao` sem valor: dê um
  `init(animacao:)` e chame `CoordenadorHumano(animacao: animacao)` no
  `makeCoordinator()` (o `montar` não precisa mais receber a animação).
Depois disso podem aparecer erros novos (o compilador para por arquivo): releia
TODOS os arquivos de `App/Sources` procurando o mesmo tipo de engano.

Não mexa em `.github/`. `ferramentas/testar.sh` passando.
Entrega: `tarefas/009-relatorio.md`.
