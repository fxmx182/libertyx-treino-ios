# Tarefa 014 — App: aba "Personal" (chat com histórico de conversas)

O servidor da 013 está em `https://treino.maupass.uk` (rota
`POST /api/personal/mensagem`, resposta em streaming SSE; leia
`servidor/README.md` e o código para o formato exato). Agora o app.

## Antes: formato das respostas (servidor/prompt.js)
O balão do chat mostra só Markdown simples. No teste real o Personal
respondeu com `##` títulos e tabela. Acrescente às instruções: "Escreva para
um chat de celular: sem tabelas e sem títulos com #; use listas com '-' e
**negrito**; parágrafos curtos." Ajuste o teste do prompt e rode
`ferramentas/testar-servidor.sh`.

## Parte A — Core (testável aqui)
`Core/Sources/TreinoCore/Personal/`:
- `MensagemDoChat` (id, papel `.usuario|.personal`, texto, data) e `Conversa`
  (id, titulo, criadaEm, atualizadaEm, mensagens). Título automático = 1ª
  mensagem do usuário cortada em 40 caracteres (sem quebrar palavra, com "…").
- `ArquivoDeConversas: Codable`: conversas (mais recente primeiro),
  `nova()`, `apagar(id:)`, `acrescentar(_:em:)`, `atualizarUltimaDoPersonal(texto:)`
  (para o streaming), `codificar()/decodificar(_:)`.
- `PerfilDoAluno: Codable` (nome, idade, sexo, pesoKg, alturaCm, objetivo,
  nivel, diasPorSemana, restricoes, alimentacao — tudo opcional) com
  `imc` calculado.
- `PedidoAoPersonal`: monta o JSON do corpo da 013 a partir da conversa
  (últimas 20 mensagens), do perfil e do `Historico` (registros dos últimos 7
  dias → `treinosRecentes`, no máx. 30 itens).
- `LeitorDeEventos`: recebe linhas do SSE e devolve `.texto(String)`,
  `.fim`, `.erro(String)`; ignora linhas vazias/comentários.
Testes de tudo isso (título, ordem, corte em 20, treinos dos 7 dias, leitor
com pedaços, erro, linha quebrada).

## Parte B — App
1. **Aba nova "Personal"** entre Treinar e Histórico, ícone
   `bubble.left.and.text.bubble.right.fill`.
2. **Lista de conversas** (`ConversasView`): cartões com título, data
   relativa e prévia da última mensagem; botão grande "Nova conversa" em ouro;
   deslizar para apagar (com confirmação). Vazio → mascote em SF Symbol
   (`figure.strengthtraining.functional`) e "Pergunte ao seu Personal".
3. **Conversa** (`ChatView`):
   - Balões: usuário à direita em ouro (texto escuro), Personal à esquerda na
     superfície escura com um pequeno avatar circular em ouro com
     `dumbbell.fill`. Texto do Personal com Markdown simples
     (`AttributedString(markdown:options: .init(interpretedSyntax:
     .inlineOnlyPreservingWhitespace))`), selecionável; menu de contexto
     "Copiar".
   - Streaming: o texto vai aparecendo; enquanto não chega o 1º pedaço, três
     pontinhos animados. Botão de **parar** no lugar do enviar.
   - Conversa vazia: aviso discreto "Orientações gerais; não substitui médico
     ou nutricionista." + 4 sugestões em chips: "Monte um treino de 4 dias",
     "Quanto de proteína devo comer?", "Cardápio para emagrecer",
     "Como melhorar meu supino?".
   - Campo de texto com várias linhas (`TextField(axis: .vertical)`,
     `lineLimit(1...5)`), botão enviar (`arrow.up.circle.fill`).
   - Erros (sem internet, 429, 503, 401): balão de sistema com a mensagem do
     servidor (ou uma em pt-BR) e botão "Tentar de novo".
   - Rola sozinho para a última mensagem (`ScrollViewReader`).
4. **Perfil** (`PerfilView`): formulário (nome, idade, sexo, peso, altura,
   objetivo, nível, dias por semana, lesões/restrições, alimentação) em
   Ajustes → "Meu perfil", e oferecido na 1ª vez que abrir a aba Personal
   ("Conte um pouco sobre você" com "Agora não").
5. **Rede** (`ClienteDoPersonal`): `URLSession.shared.bytes(for:)`, lê
   `lines` e passa ao `LeitorDeEventos`. URL e chave vêm do Info.plist:
   `PersonalURL` (`https://treino.maupass.uk`) e `PersonalChave`
   (`$(PERSONAL_CHAVE)` — o CI preenche; não escreva a chave em lugar nenhum).
   `X-Aparelho` = UUID gerado uma vez e guardado em `UserDefaults`.
   Cancelar a `Task` ao parar/sair.
6. **Guardar**: `ConversasStore` (@Observable) salva o `ArquivoDeConversas`
   em `Application Support/conversas.json` (mesmo jeito do HistoricoStore);
   `PerfilStore` em `perfil.json`. Salvar ao fim de cada resposta (não a cada
   pedaço).

Mesmo tema preto e ouro. Arquivos ≤ ~200 linhas (pasta `App/Sources/Personal/`).
Textos com acento. O App não compila aqui: revise cada API do iOS 17.
`ferramentas/testar.sh` passando. Entrega: `tarefas/014-relatorio.md`.
