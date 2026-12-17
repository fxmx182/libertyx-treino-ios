# Tarefa 015 — Erros de compilação da 014 (Xcode 27.1, iOS 17)

Corrija os 14 erros. Dicas:
- `Secao` foi declarada duas vezes (DetalheExercicioView e outro arquivo):
  renomeie uma (e ajuste o rótulo `titulo:` × `texto:`).
- `AttributionOptions` não existe: use
  `AttributedString(markdown: texto, options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace))`.
- `.background(view, in: shape)` só aceita ShapeStyle: use
  `.background { forma.fill(...) }` ou `.background(cor, in: forma)`.
- `? :` com `LinearGradient` e `Color`: embrulhe os dois em `AnyShapeStyle(...)`.
- `.tag(x)` em Optional: use `.tag(Optional(valor))` com o tipo Hashable certo
  (o enum precisa ser `Hashable`; no Core enums com rawValue já são).
- `ClienteDoPersonal`: `URLRequest` tem `timeoutInterval` (não
  `timeoutIntervalForRequest`); o que é `async` precisa de `await`; `try` onde
  lança; para juntar bytes use `String(decoding: Data(bytes), as: UTF8.self)`
  com `bytes: [UInt8]`; o `init` de `LeitorDeEventos` no Core precisa ser
  `public init()`.
- `perfil` com setter privado no store: dê um método `atualizar(_:)` no
  `PerfilStore` ou exponha o setter.
Depois RELEIA `App/Sources/Personal/` inteiro atrás do mesmo tipo de erro.
`ferramentas/testar.sh` passando. Entrega: `tarefas/015-relatorio.md` (curto).

## Erros
```
App/Sources/DetalheExercicioView.swift:13:22: error: incorrect argument label in call (have 'texto:_:', expected 'titulo:_:')
App/Sources/DetalheExercicioView.swift:76:16: error: invalid redeclaration of 'Secao'
App/Sources/Personal/BalaoDoChat.swift:19:22: error: cannot find 'AttributionOptions' in scope
App/Sources/Personal/BalaoDoChat.swift:57:10: error: instance method 'background(_:in:fillStyle:)' requires that 'some View' conform to 'ShapeStyle'
App/Sources/Personal/CampoDeMensagem.swift:47:56: error: result values in '? :' expression have mismatching types 'LinearGradient' and 'Color'
App/Sources/Personal/CamposDoPerfil.swift:57:28: error: referencing instance method 'tag(_:includeOptional:)' on 'Optional' requires that 'T' conform to 'Hashable'
App/Sources/Personal/ClienteDoPersonal.swift:108:13: error: errors thrown from here are not handled
App/Sources/Personal/ClienteDoPersonal.swift:108:50: error: initializer 'init(decoding:as:)' requires that 'UInt8' conform to 'Collection'
App/Sources/Personal/ClienteDoPersonal.swift:57:19: error: expression is 'async' but is not marked with 'await'
App/Sources/Personal/ClienteDoPersonal.swift:60:22: error: 'LeitorDeEventos' initializer is inaccessible due to 'internal' protection level
App/Sources/Personal/ClienteDoPersonal.swift:75:20: error: value of type 'URLRequest' has no member 'timeoutIntervalForRequest'
App/Sources/Personal/PerfilView.swift:126:63: error: cannot assign to property: 'perfil' setter is inaccessible
App/Sources/Personal/PerfilView.swift:49:63: error: cannot assign to property: 'perfil' setter is inaccessible
App/Sources/Personal/PerfilView.swift:94:78: error: cannot assign to property: 'perfil' setter is inaccessible
```
