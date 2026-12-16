# LibertyX Treino — regras para quem programa

App de musculação para iPhone (iOS 17+, SwiftUI). Quem escreve o código é você.
Cada trabalho chega como um arquivo em `tarefas/`. Faça só o que a tarefa pede.

## Regras fixas

1. Trabalhe só dentro desta pasta. Não use git, não instale nada, não acesse a internet.
2. Antes de terminar, rode `ferramentas/testar.sh` e só pare quando tudo passar.
   Se um teste falhar, corrija o código (não apague nem enfraqueça o teste).
3. Não repita o mesmo comando mais de 2 vezes seguidas. Se algo for negado ou
   não funcionar, mude de abordagem ou anote o problema no relatório e pare.
4. Termine SEMPRE escrevendo `tarefas/NNN-relatorio.md` (mesmo número da tarefa):
   o que fez, arquivos criados/alterados, resultado dos testes (cole o resumo)
   e qualquer dúvida ou coisa que ficou faltando. Seja honesto: se algo não
   funcionou, diga.
5. Código e comentários em português, nomes de tipos/funções em português sem
   acento (ex.: `CalculadoraDeAnilhas`, `estimarUmRM`). Textos do app em pt-BR.
6. Nada de dependências externas. Só Foundation no pacote `Core`.

## Estrutura

- `Core/` — pacote Swift `TreinoCore`: modelos, cálculos e o esqueleto do
  avatar. Não pode importar UIKit/SwiftUI/SceneKit (roda testes no Linux).
  Testes em `Core/Tests/TreinoCoreTests/` com XCTest.
- `App/` — o app iOS (SwiftUI/SceneKit). Só compila no CI do macOS; não dá para
  testar aqui, então mantenha a lógica no `Core` e o `App` fino.
- `Dados/exercicios/` — um JSON por exercício (catálogo + animação do avatar).
- `ferramentas/` — scripts. `testar.sh` roda `swift test` do Core em Docker.

## Comandos

- `ferramentas/testar.sh` — compila e testa o Core (demora ~1 min na 1ª vez).
- `ferramentas/testar.sh --filter NomeDoTeste` — roda só alguns testes.
