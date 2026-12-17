# Tarefa 013 — relatório (servidor do Personal IA)

## O que fez

O commit anterior (`fad4db3`) tinha trazido só o arquivo da tarefa e o script
`ferramentas/testar-servidor.sh` — **nenhum código do servidor existia**. Então
o trabalho foi todo do zero: a pasta `servidor/` com 12 arquivos de código, o
`README.md` e 6 arquivos de teste (19 no total).

Node 22, **sem nenhuma dependência** — só `node:http`, `node:crypto`, `node:fs`,
`node:path`, `node:string_decoder`, `node:test` e o `fetch` global.

Rotas:

- `GET /api/saude` → `{"ok":true}`, sem chave e sem aparelho.
- `POST /api/personal/mensagem` → exige `X-Chave-App` (comparação em tempo
  constante: sha256 dos dois lados + `timingSafeEqual`, para não vazar o tempo
  da comparação) e `X-Aparelho`. Responde em `text/event-stream` com
  `data: {"texto":"…"}` pedaço a pedaço, `data: {"fim":true}` no fim e
  `data: {"erro":"…"}` se a IA cair no meio do stream.

Erros antes do stream (ainda dá para mandar status de verdade): 401 chave
errada, 400 corpo sem JSON / sem `mensagens` / papel desconhecido / última
mensagem do personal / texto > 4.000 caracteres / corpo > 200 KB / aparelho
ausente, 429 limite estourado, 503 IA fora do ar ou fila cheia. Todos os textos
em pt-BR, com acento.

Regras que a tarefa pedia e estão implementadas:

- **Limites por aparelho**: 30/h e 150/dia, gravados em `DADOS/uso.json` com
  escrita atômica (`.tmp` + `renameSync`), marcas mais velhas que 24 h podadas.
  A hora conta de ponta a ponta (`>=`), então a 31ª mensagem só passa depois de
  uma hora cheia.
- **Corte do histórico**: só as últimas 20 mensagens e no máximo ~16.000
  caracteres para a IA (tira das mais antigas; nunca corta até ficar vazio).
- **Fila**: um pedido por vez, até 6 em espera → 503 "O personal está atendendo
  outras pessoas, tente em instantes"; 3 min por resposta, e no tempo estourado
  o `fetch` é abortado (503).
- **Desconexão**: se o app cai no meio, o sinal combinado
  (`AbortSignal.any` da fila + queda do cliente) aborta a chamada à IA em vez de
  deixar ela trabalhando. A queda do cliente encerra em silêncio, sem erro.
- **Prompt** (`prompt.js`): identidade de personal/nutricionista, tom, uso do
  perfil e dos treinos recentes, técnica e progressão, piso de 1.200 kcal (mulher)
  e 1.500 kcal (homem), nada de dose de anabolizante/hormônio/droga, conduta
  diante de transtorno alimentar, recusa de assunto fora da área, tudo em pt-BR.
  Perfil e treinos entram sanitizados: números no intervalo, enums fechados,
  campos desconhecidos descartados e quebras de linha removidas (para não criar
  papel novo no prompt).
- **Logs**: só aparelho (8 primeiros caracteres), bytes e ms. Nunca o texto.

O `README.md` traz o comando de arranque, a tabela das variáveis de ambiente
(`PORTA`, `IA_URL`, `IA_CHAVE_ARQUIVO`, `IA_MODELO`, `CHAVE_APP`, `DADOS`,
`LIMITE_HORA`, `LIMITE_DIA`), as rotas e onde ficam os testes.

## Arquivos criados (19)

Código: `index.js` (arranque e avisos de configuração), `configuracao.js`,
`respostas.js`, `contador-uso.js`, `fila.js`, `mensagens.js`, `perfil.js`,
`prompt.js`, `ia.js`, `servidor.js`, `README.md`.

Testes: `ajuda-testes.js` e `ia-falsa.js` (ajuda), `chaves-e-corpo.test.js`,
`corte.test.js`, `limites.test.js`, `prompt.test.js`, `streaming.test.js`,
`fila-e-falhas.test.js`.

Nada de `App/` nem de `Core/` foi tocado, como a tarefa manda.

## Testes

`ferramentas/testar-servidor.sh --test-reporter=spec` (Docker, `--network none`;
a IA falsa é um servidor local, nada sai do contêainer):

```
ℹ tests 34
ℹ pass 34
ℹ fail 0
ℹ duration_ms 2333.94606
```

A primeira rodada deu 28 verdes e 6 vermelhas. O que corrigi:

1. Corpo acima de 200 KB devolvia `fetch failed` — o socket morria antes de
   qualquer resposta. `lerCorpo` agora responde 400 e só depois fecha.
2. `Body has already been read` na fila cheia — os testes leem o corpo duas
   vezes; agora leem uma vez como texto.
3. Três testes caíam em "Cannot access 'relogio' before initialization" (variável
   chamada igual à função); renomeei as locais.
4. Repetições negativas são arrumadas para 1 (não viram `null`) — ajustei a
   expectativa do teste de perfil.
5. A janela da hora é de ponta a ponta — o teste agora avança `HORA + 60 s`.

O teste "app que desconecta" demorava 4 s: o `close()` esperava o keep-alive do
`fetch`. `closeAllConnections()` nos dois helpers derrubou a suíte de 5,8 s para
2,3 s e o teste para 43 ms.

## Dúvidas / o que ficou faltando

**`index.js` nunca foi executado nem checado.** Queria rodar
`node --check servidor/index.js`, mas o comando foi negado pela camada de
permissão e, pela regra 3 do `CLAUDE.md`, não insisti. O arquivo tem 25 linhas e
só liga `lerConfiguracao` → `criarContador` → `criarFila` → `criarServidor`,
todas com as assinaturas que os testes usam (os testes montam o servidor pela
mesma `criarServidor`, sem passar por `index.js`). Ou seja: **as 34 verdes não
provam que o arranque funciona**; vale o primeiro `node servidor/index.js` na
máquina. É o primeiro lugar para olhar se der problema.

Outros pontos honestos:

1. **O limite é cobrado antes de a IA responder.** Se a IA falhar, a mensagem
   conta igual no limite do dia. É escolha minha (mais simples e previsível); se
   preferir devolver a mensagem, é mover o `contador.registrar` para depois do
   stream — mas aí um stream longo deixa de contar nada.
2. **`DADOS/uso.json` cresce com um registro por aparelho.** Podagem de 24 h
   resolve o tamanho, mas não há expiração de aparelhos mortos além disso.
3. **A chave da IA é lida uma vez no arranque** (como a tarefa pede). Trocar a
   chave exige reiniciar o servidor.
4. **Nada de CORS nem de HTTPS.** O app vai falar com o servidor na rede local;
   se for pela internet, precisa de um proxy com TLS por fora.
5. **A IA de verdade não foi chamada.** Todo teste usa a IA falsa; o formato do
   pedido (`model`, `messages`, `stream`, `temperature`, `max_tokens`,
   `Authorization: Bearer`) confere com o que a tarefa descreveu, mas nunca vi
   uma resposta real do `qwen4`. Se o endpoint exigir algo diferente (por
   exemplo um caminho `/v1/chat/completions` que o `IA_URL` já traz), ajusta-se
   no `IA_URL`, sem mexer no código.