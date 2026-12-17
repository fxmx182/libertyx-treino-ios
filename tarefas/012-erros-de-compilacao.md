# Tarefa 012 — Erros de compilação do App (Xcode 27.1, iOS 17)

O CI compilou o App e deu os 70 erros abaixo. Corrija TODOS. Dicas por tipo:

- **`private` entre arquivos**: `AcoesDoExercicio.swift` é uma `extension
  ExercicioView` em OUTRO arquivo, então não enxerga `@State private var`.
  Troque esses `private` (sessao, repeticoes, peso, telaRealizado, fechar,
  pulso…) por acesso interno (sem `private`). Idem `ChipsDeEquipamento`.
- **Sombra de nomes**: em `GrupoVisual`, `static func cor(_ grupo:)` esconde
  a função global `cor(_ hex: Int)` → chame `Tema`/global por outro nome
  (ex.: renomeie a global para `corHex(_:)` em todo o app, ou a do grupo para
  `corDoGrupo`). Em `Formatacao`, o parâmetro `data` esconde a função
  `data(_:estilo:)`, e `Date.FormatStyle(...).date(...)`/`.time(...)` não
  existem: use
  `data.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(local))`
  e `data.formatted(.dateTime.hour().minute().locale(local))`, e para o dia
  do histórico `data.formatted(.dateTime.day().month(.abbreviated).year().locale(local))`.
- **`singular:plural:`**: as chamadas da sua função de plural estão sem os
  rótulos; ponha os rótulos em TODAS as chamadas (procure com grep).
- `PreferenciasStore.swift:22`: chamada que pode lançar sem `try` (use `try?`
  ou `do/catch`).
- `Confete.swift:42`: `Canvas` — `context.fill(path, with: .color(cor))`.
- `buttonStyle` sem correspondência: o `BotaoOuro` precisa ser usado como
  `.buttonStyle(BotaoOuro())` e ser `struct BotaoOuro: ButtonStyle`; confira a
  assinatura (`func makeBody(configuration: Configuration) -> some View`) e se
  não é `private`.
- `ExercicioView.swift:32`: membro `static` usado na instância
  (`Self.sessaoNovas(...)` ou tire o `static`).

Depois de corrigir, RELEIA todos os arquivos de `App/Sources` procurando os
mesmos tipos de erro (o compilador mostra só parte de cada vez).
`ferramentas/testar.sh` passando. Entrega: `tarefas/012-relatorio.md` (curto).

## Erros
```
App/Sources/CartaoDeGrupo.swift:18:37: error: missing argument labels 'singular:plural:' in call
App/Sources/CartaoDeHoje.swift:63:43: error: missing argument labels 'singular:plural:' in call
App/Sources/DetalheExercicioView.swift:67:13: error: 'ChipsDeEquipamento' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:10:68: error: 'repeticoes' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:10:9: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:11:62: error: 'peso' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:14:22: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:17:50: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:18:50: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:25:9: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:31:9: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:32:22: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:34:50: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:35:50: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:40:9: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:46:9: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:47:9: error: 'telaRealizado' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:54:9: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:55:9: error: 'telaRealizado' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:60:9: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:61:9: error: 'telaRealizado' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:66:57: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:67:9: error: 'fechar' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:72:9: error: 'fechar' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:77:15: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:79:9: error: 'telaRealizado' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:84:50: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:86:9: error: 'repeticoes' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:87:9: error: 'peso' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:92:21: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:93:9: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:94:38: error: 'sessao' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:98:9: error: 'pulso' is inaccessible due to 'private' protection level
App/Sources/Exercicio/AcoesDoExercicio.swift:99:65: error: 'pulso' is inaccessible due to 'private' protection level
App/Sources/Exercicio/Confete.swift:42:46: error: missing argument for parameter 'with' in call
App/Sources/Exercicio/Confete.swift:42:60: error: cannot infer contextual base in reference to member 'color'
App/Sources/Exercicio/Confete.swift:42:60: error: extra argument 'withStyle' in call
App/Sources/Exercicio/ExercicioView.swift:135:18: error: no exact matches in call to instance method 'buttonStyle'
App/Sources/Exercicio/ExercicioView.swift:32:39: error: static member 'sessaoNovas' cannot be used on instance of type 'ExercicioView'
App/Sources/Exercicio/TelaRealizado.swift:34:22: error: no exact matches in call to instance method 'buttonStyle'
App/Sources/Formatacao.swift:19:74: error: type 'Date.FormatStyle.DateStyle' has no member 'full'
App/Sources/Formatacao.swift:20:21: error: static member 'date' cannot be used on instance of type 'Date.FormatStyle'
App/Sources/Formatacao.swift:20:53: error: referencing static method 'date(_:locale:timeZone:calendar:)' on 'RegexComponent' requires the types 'Date.FormatStyle' and 'Date.ParseStrategy' be equivalent
App/Sources/Formatacao.swift:20:58: error: missing arguments for parameters 'locale', 'timeZone' in call
App/Sources/Formatacao.swift:20:66: error: value of type 'Date.ParseStrategy' has no member 'description'
App/Sources/Formatacao.swift:26:16: error: static member 'time' cannot be used on instance of type 'Date.FormatStyle'
App/Sources/Formatacao.swift:26:48: error: referencing static method 'time(pattern:)' on 'FormatStyle' requires the types 'Date.FormatStyle' and 'Duration.TimeFormatStyle' be equivalent
App/Sources/Formatacao.swift:26:53: error: missing argument label 'pattern:' in call
App/Sources/Formatacao.swift:26:54: error: type 'Duration.TimeFormatStyle.Pattern' has no member 'short'
App/Sources/Formatacao.swift:26:61: error: value of type 'Date.FormatStyle' has no member 'description'
App/Sources/Formatacao.swift:33:16: error: cannot call value of non-function type 'Date'
App/Sources/Formatacao.swift:33:36: error: cannot infer contextual base in reference to member 'medium'
App/Sources/Formatacao.swift:94:24: error: missing argument labels 'singular:plural:' in call
App/Sources/HistoricoView.swift:109:42: error: missing argument labels 'singular:plural:' in call
App/Sources/HistoricoView.swift:143:42: error: missing argument labels 'singular:plural:' in call
App/Sources/HistoricoView.swift:76:37: error: missing argument labels 'singular:plural:' in call
App/Sources/InicioView.swift:143:37: error: missing argument labels 'singular:plural:' in call
App/Sources/ListaDoGrupoView.swift:83:41: error: missing argument labels 'singular:plural:' in call
App/Sources/PreferenciasStore.swift:22:25: error: call can throw but is not marked with 'try'
App/Sources/Tema/GrupoVisual.swift:10:34: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:11:34: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:12:34: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:13:35: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:14:34: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:15:35: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:16:40: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:17:35: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:18:34: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:19:40: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
App/Sources/Tema/GrupoVisual.swift:9:33: error: cannot convert value of type 'Int' to expected argument type 'GrupoDoApp'
```
