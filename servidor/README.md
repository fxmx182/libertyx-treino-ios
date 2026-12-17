# Servidor do Personal IA

Chat do "Personal LibertyX" (personal trainer + nutricionista). O app fala com
este servidor; ele guarda a chave da IA local, as instruções e os limites de uso.
Node 22, **sem dependências** (só `node:http`, `fetch`, `node:crypto`, `node:test`).

## Rodar

```sh
PORTA=8799 \
IA_URL=http://127.0.0.1:8097/v1/chat/completions \
IA_CHAVE_ARQUIVO=/caminho/para/chave.txt \
IA_MODELO=qwen4 \
CHAVE_APP=segredo-do-app \
DADOS=/caminho/para/dados \
LIMITE_HORA=30 LIMITE_DIA=150 \
node servidor/index.js
```

| Variável | Padrão | O que é |
| --- | --- | --- |
| `PORTA` | 8799 | porta do servidor |
| `IA_URL` | — | endpoint OpenAI-compatible da IA local |
| `IA_CHAVE_ARQUIVO` | — | arquivo com a chave da IA (lido uma vez, no arranque) |
| `IA_MODELO` | `qwen4` | modelo passado na chamada |
| `CHAVE_APP` | — | segredo que o app manda em `X-Chave-App` |
| `DADOS` | `.` | pasta do contador de uso (`uso.json`) |
| `LIMITE_HORA` / `LIMITE_DIA` | 30 / 150 | mensagens por aparelho |

Sem `IA_URL`, `CHAVE_APP` ou chave da IA o servidor sobe e avisa no log: a saúde
responde, as conversas devolvem erro.

## Rotas

- `GET /api/saude` → `{ok:true}`, sem chave.
- `POST /api/personal/mensagem`, cabeçalhos `X-Chave-App` e `X-Aparelho`, corpo:

```json
{ "mensagens": [{"papel": "usuario", "texto": "..."}],
  "perfil": {"nome": "", "idade": 30, "sexo": "feminino", "pesoKg": 62, "objetivo": "emagrecimento"},
  "treinosRecentes": [{"data": "2026-12-17", "exercicio": "Supino reto", "series": 4, "repeticoes": 8, "volumeKg": 1200}] }
```

Resposta em stream (`text/event-stream`): `data: {"texto":"pedaço"}` até o fim,
`data: {"fim":true}`. Erros antes de começar são JSON com status (401 chave,
400 corpo, 429 limite, 503 IA fora do ar ou fila cheia); erro no meio do stream
vira `data: {"erro":"..."}`.

## Testes

`ferramentas/testar-servidor.sh` — roda `node --test` em `servidor/`, sem rede
(a IA vira um servidor falso local dentro do teste).