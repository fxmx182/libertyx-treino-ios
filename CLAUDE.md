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
7. Arquivos pequenos: no máximo ~200 linhas por arquivo e por chamada de
   Write. Teste grande vira vários arquivos (`EsqueletoBracosTests.swift`,
   `EsqueletoPernasTests.swift`...). Resposta longa demais é cortada no meio.

## Estrutura

- `servidor/` — servidor do chat Personal IA (Node 22, sem dependências).
- `Core/` — pacote Swift `TreinoCore`: modelos, cálculos e o esqueleto do
  avatar. Não pode importar UIKit/SwiftUI/SceneKit (roda testes no Linux).
  Testes em `Core/Tests/TreinoCoreTests/` com XCTest.
- `App/` — o app iOS (SwiftUI/SceneKit). Só compila no CI do macOS; não dá para
  testar aqui, então mantenha a lógica no `Core` e o `App` fino.
- `Dados/exercicios/` — um JSON por exercício (catálogo + animação do avatar).
- `ferramentas/` — scripts. `testar.sh` roda `swift test` do Core em Docker.

Ignore `.venv/`, `.cache-swift/`, `logs/` e `.git/` (são enormes e não são
código). Para listar arquivos: `find Core App Dados ferramentas tarefas -type f`.

## Comandos

- `ferramentas/testar.sh` — compila e testa o Core (demora ~1 min na 1ª vez).
  Chame EXATAMENTE assim, da raiz do projeto: sem `bash` na frente, sem `cd`,
  sem `| tail` ou outros pipes. Não chame `docker` direto: é bloqueado.
- `ferramentas/testar.sh --filter NomeDoTeste` — roda só alguns testes.
- `ferramentas/blender.sh script.py args` — Blender 4.2 sem janela (avatar humano).
- `ferramentas/quadros.sh Dados/exercicios/x.json 48` — posições das juntas por
  quadro em `.cache-avatar/quadros/<id>.json`.
- `ferramentas/testar-servidor.sh` — testes do servidor do chat (`servidor/`, Node 22).
- `ferramentas/acentuar.py` — mostra palavras sem acento nos JSON de exercícios
  (`--gravar` corrige). Todo texto do app e dos dados é pt-BR COM acento.
- `externos/` é só leitura (Blender e recursos baixados); não liste a pasta toda.
