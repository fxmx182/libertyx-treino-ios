# Tarefa 018 — Acabamento do redesenho (visto nas capturas do simulador)

As capturas mostraram estes defeitos. Corrija todos:

## Modo captura (dados de demonstração errados)
1. `exercicio-serie` aparece em DESCANSO. Tem de mostrar a fase **emSerie**:
   série 1 já feita há MAIS que o descanso (ex.: concluída há 5 min e o
   descanso encerrado/pulado), anel "SÉRIE 2 de 4", botão "Concluir série 2".
2. `exercicio-descanso`: descanso com ~0:42 restando (concluída há 18 s com
   descanso de 60 s) — confira a conta.
3. `realizado` mostra 1 série / 10 reps / tempo "—" / 400 kg. Tem de mostrar
   4 séries, 40 repetições, 1.600 kg, 6:12 (série 1 há 6 min 12 s).
4. `conversa` aparece vazia (sugestões). Tem de abrir uma conversa com 4
   mensagens de demonstração (pergunta, resposta com lista e **negrito**,
   pergunta, resposta).

## Visual
5. Início, cartões de grupo: o símbolo grande de fundo está forte demais e
   briga com o texto. Opacidade 0,05, tamanho ~90 pt, deslocado para fora do
   canto inferior direito (só metade aparece, `clipped` no cartão), e NUNCA
   atrás do nome. Todos os cartões com a mesma altura (120) e o nome sempre
   na mesma linha de base.
6. Barra de abas flutuante cobre o fim das listas: dê `safeAreaInset(edge:
   .bottom)` / espaço de ~90 pt no fim de toda lista/rolagem das abas.
7. "Sua semana": barras de verdade (largura ~14, cantos 7); dia sem treino =
   barrinha de 6 pt na cor da linha fina (não vazio); hoje com o rótulo em
   ouro. Rótulos dos dias com a inicial certa em ordem (seg…dom ou os 7
   últimos dias terminando hoje — e então use 3 letras: "SEG", "TER"…
   para não ficar "S S D S").
8. Lista do Personal: o cabeçalho "Personal LibertyX" quebra em 2 linhas
   espremido por "3 CONVERSAS". Ponha o contador embaixo, junto do
   subtítulo ("Treino e nutrição · 3 conversas"), título numa linha só.
9. A prévia das conversas mostra markdown cru (`**Treino de peito**`, ` - `).
   Limpe para texto simples (tirar `**`, `#`, `- ` de início de linha,
   juntar linhas com " · ") — função testável no Core
   (`TextoSimples.deMarkdown(_:)` com testes).
10. Realizado: o espaço vazio entre a grade e o botão é grande. Centralize
    o bloco medalha+título+grade na altura e deixe o botão embaixo; inclua o
    "Mais uma série" (texto) abaixo do "Concluir".
11. Histórico: o fundo de cartão atrás do cabeçalho "DEZEMBRO DE 2026 /
    Histórico" aparece cortado. Cabeçalho sem cartão; só o resumo (treinos,
    séries, volume) num cartão próprio abaixo do título.
12. Textos sem acento na tela (ex.: "Intermediario" no Perfil). Procure em
    todo `App/` e `Core/Sources` por textos visíveis sem acento
    (intermediario, avancado, iniciante ok, musculo, maquina, serie, repeticoes,
    exercicio, historico, nutricao, proteina, configuracoes…) e corrija só nas
    STRINGS mostradas ao usuário (nunca em nomes de tipos/casos/chaves JSON).

Mantenha tudo funcionando. `ferramentas/testar.sh` passando.
Entrega: `tarefas/018-relatorio.md` (curto).
