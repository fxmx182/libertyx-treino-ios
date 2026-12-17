# Tarefa 013 — Servidor do "Personal IA" (chat de personal + nutricionista)

O app vai ganhar um chat com um **personal trainer e nutricionista virtual**.
Quem responde é a IA local da casa (servidor compatível com OpenAI). O iPhone
NÃO fala direto com ela: fala com este servidor, que guarda a chave, as
instruções do personal e os limites de uso.

Pasta nova `servidor/`, **Node 22 sem dependências** (só `node:http`,
`fetch`, `node:crypto`, `node:test`). Arquivos pequenos (≤ ~200 linhas).
Testes: `ferramentas/testar-servidor.sh` (roda `node --test` em `servidor/`).

## Configuração (variáveis de ambiente)
`PORTA` (8799), `IA_URL` (ex.: `http://127.0.0.1:8097/v1/chat/completions`),
`IA_CHAVE_ARQUIVO` (arquivo com a chave da IA; leia uma vez), `IA_MODELO`
(`qwen4`), `CHAVE_APP` (segredo que o app manda), `DADOS` (pasta para o
contador de uso), `LIMITE_HORA` (30), `LIMITE_DIA` (150).

## Rotas
- `GET /api/saude` → `{ok:true}` (sem chave).
- `POST /api/personal/mensagem` — cabeçalhos `X-Chave-App` (tem de bater com
  `CHAVE_APP`, comparação em tempo constante) e `X-Aparelho` (UUID do
  aparelho). Corpo JSON:
  ```json
  { "mensagens": [ {"papel":"usuario"|"personal", "texto":"..."} ],
    "perfil": { "nome":"", "idade":30, "sexo":"masculino|feminino|outro",
                "pesoKg":80, "alturaCm":178, "objetivo":"hipertrofia|emagrecimento|condicionamento|saude|forca",
                "nivel":"iniciante|intermediario|avancado", "diasPorSemana":4,
                "restricoes":"lesão no joelho...", "alimentacao":"vegetariano..." },
    "treinosRecentes": [ {"data":"2026-12-17","exercicio":"Supino reto","series":4,"repeticoes":40,"volumeKg":1200} ] }
  ```
  Tudo opcional menos `mensagens` (a última tem de ser do usuário).
  Resposta: **streaming** `text/event-stream`:
  `data: {"texto":"pedaço"}\n\n` … e no fim `data: {"fim":true}\n\n`; erro
  no meio → `data: {"erro":"mensagem em pt-BR"}\n\n`.
- Erros antes de começar: 401 chave errada, 400 corpo inválido (mensagem em
  pt-BR no JSON `{erro}`), 429 limite ("Você usou o limite de mensagens desta
  hora; volte em X min."), 503 IA fora do ar ou ocupada demais.

## Regras
- **Limites**: por aparelho, 30 mensagens/hora e 150/dia (persistir em
  `DADOS/uso.json`, gravação atômica: escreve `.tmp` e renomeia). Texto de
  cada mensagem ≤ 4.000 caracteres; só as **últimas 20** mensagens vão para a
  IA e no máximo ~16.000 caracteres no total (corte as mais antigas). Corpo ≤
  200 KB. Campos de perfil limitados e limpos (sem quebrar o prompt).
- **Fila**: a IA atende 1 pedido por vez. Uma fila no servidor (máx. 6 à
  espera); se estiver cheia → 503 "O personal está atendendo outras pessoas,
  tente em instantes". Tempo máximo de uma resposta: 3 min (aborte o fetch).
  Se o app desconectar no meio, aborte o pedido à IA.
- **Instruções do personal** (`servidor/prompt.js`, em pt-BR com acento),
  montadas com o perfil e os treinos recentes. Conteúdo mínimo:
  - Você é o "Personal LibertyX": personal trainer e nutricionista virtual,
    direto, motivador, prático; respostas curtas por padrão (listas, séries ×
    reps, descanso, carga sugerida), mais longas só se pedirem (ex.: montar um
    treino da semana ou um cardápio).
  - Usa o perfil e os treinos recentes para personalizar; se faltar dado
    importante (peso, objetivo, lesões), pergunta antes de prescrever.
  - Treino: prioriza técnica e progressão; sugere exercícios que existem em
    academias comuns.
  - Nutrição: orientações gerais (calorias e proteína estimadas, exemplos de
    refeições, hidratação); NUNCA menos de 1.200 kcal/dia para mulher ou
    1.500 para homem; nada de dietas extremas.
  - Segurança: não é médico nem substitui nutricionista/médico; dor forte,
    lesão, doença, gravidez, remédios → orienta procurar um profissional;
    não dá doses de anabolizantes, hormônios ou remédios; sinais de
    transtorno alimentar → acolhe e sugere ajuda profissional, sem números
    de restrição.
  - Fora do tema (política, código etc.) → recusa curta e volta ao treino.
  - Responde em português do Brasil, com acento.
- Chamada à IA: `POST IA_URL` com `{model, messages:[system, ...], stream:true,
  temperature:0.7, max_tokens:1200}` e `Authorization: Bearer <chave>`;
  repasse os `choices[0].delta.content` como pedaços. Ignore
  `reasoning_content` se vier.
- Logs só com aparelho (8 primeiros caracteres), tamanho e tempo — **nunca o
  texto das conversas**.

## Testes (node:test, sem rede: a IA vira um servidor falso local no teste)
Chave errada 401; corpo inválido 400; limite/hora e limite/dia 429 (com
relógio injetável); corte das 20 mensagens/16k caracteres; prompt contém o
perfil e não deixa injetar quebras de papel; streaming repassa os pedaços na
ordem e termina com `fim`; IA fora → 503; fila cheia → 503; cliente que
desconecta aborta a chamada à IA.

Entrega: `servidor/` + `servidor/README.md` (como rodar) +
`tarefas/013-relatorio.md`. Não mexa no `App/` nem no `Core/` nesta tarefa.
