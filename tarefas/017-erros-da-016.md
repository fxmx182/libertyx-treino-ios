# Tarefa 017 — Erros de compilação da 016 (Xcode 27.1, iOS 17)

Corrija os erros abaixo. Lembretes que valem para todo o App:
- `Double` × `Int` não convertem sozinhos (`Int(x)`, `Double(n)`); o descanso
  das Preferências é `TimeInterval`.
- `let` não pode ser alterado: use `var` ou monte o valor já pronto.
- `? :` com tipos diferentes de estilo: `AnyShapeStyle(...)` nos dois lados.
- A ordem dos argumentos tem de ser a da declaração; rótulos iguais aos da
  função (`altura:` × `vertical:` — confira a assinatura e ajuste a chamada).
- Membro `static` usado em instância: `Self.abas` / `TreinoApp.abas`.
- Chamada sem o parâmetro `perfil:`: passe o store/perfil certo.
Depois, RELEIA todos os arquivos que a 016 criou ou mudou atrás do mesmo
tipo de erro (o compilador mostra só parte de cada vez).
`ferramentas/testar.sh` passando. Entrega: `tarefas/017-relatorio.md` (curto).

## Erros
```
App/Sources/AjustesView.swift:57:46: error: cannot convert value of type 'TimeInterval' (aka 'Double') to expected argument type 'Int'
App/Sources/AjustesView.swift:57:84: error: cannot convert value of type 'TimeInterval' (aka 'Double') to expected argument type 'Int'
App/Sources/AjustesView.swift:84:50: error: cannot convert value of type 'TimeInterval' (aka 'Double') to closure result type 'Int'
App/Sources/AjustesView.swift:85:59: error: cannot convert value of type 'Int' to expected argument type 'TimeInterval' (aka 'Double')
App/Sources/Captura/DadosDeDemonstracao.swift:127:18: error: cannot assign to property: 'terceira' is a 'let' constant
App/Sources/CartaoDeSemana.swift:75:53: error: result values in '? :' expression have mismatching types 'LinearGradient' and 'Color'
App/Sources/Exercicio/CampoDeRegistro.swift:17:66: error: argument 'texto' must precede argument 'rotulo'
App/Sources/HistoricoView.swift:169:33: error: incorrect argument label in call (have 'vertical:', expected 'altura:')
App/Sources/TreinoApp.swift:42:39: error: static member 'abas' cannot be used on instance of type 'TreinoApp'
App/Sources/TreinoApp.swift:64:92: error: missing argument for parameter 'perfil' in call
```
