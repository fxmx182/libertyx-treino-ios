# Tarefa 016 — Redesenho: premium, sóbrio, de bom gosto

O dono achou o visual fraco. Direção: **app de academia de luxo** — preto
quente, ouro só como destaque, muito respiro, tipografia forte, movimento
suave. Menos é mais: o ouro aparece no que importa (ação principal,
progresso, conquistas), não em tudo.

## Parte 0 — Modo captura (para a auditoria ver as telas)
Se o app abrir com o argumento `-captura <nome>`
(`UserDefaults.standard.string(forKey: "captura")` lê `-captura x`), ele:
usa **dados de demonstração em memória** (nada lido nem salvo em disco, sem
pedir permissão de notificação), e abre direto a tela pedida:
`inicio`, `grupo` (Peito), `exercicio-serie` (Supino reto, 1 de 4 feita, reps
10, peso 40), `exercicio-descanso` (mesma, descanso com 0:42 restando — crie
a sessão com a série concluída há 18 s), `realizado` (4 séries, 40 reps,
1.600 kg, 6:12), `historico`, `personal` (lista com 3 conversas), `conversa`
(4 mensagens de exemplo, a última do Personal com lista e negrito),
`perfil`, `ajustes`. Demo: perfil "Mauricio", 80 kg, 175 cm, hipertrofia;
histórico com treinos em 5 dos últimos 7 dias (3 dias seguidos até hoje).
Tudo isso num arquivo `App/Sources/Captura/ModoCaptura.swift` (+ dados em
`DadosDeDemonstracao.swift`), sem espalhar `if captura` pelas telas: injete
os stores de demonstração e a rota inicial.

## Parte 1 — Sistema visual (`App/Sources/Tema/`)
- **Cores**: fundo `#0B0907`; cartão `#16120D`; cartão elevado `#1F1913`;
  linha fina branca 6 %. Texto `#F5EFE6`, secundário `#9C8F7D`, terciário
  `#5E5548`. Ouro `#F5B700` com degradê `#FFE08A → #F5B700 → #C98A0B` só em
  botões principais, anéis de progresso, conquistas. Cores dos grupos
  **dessaturadas** (tons terrosos/frios suaves), usadas só nos ícones.
- **Brilho**: no topo de Início e da tela do exercício, um brilho radial
  dourado bem fraco (opacidade 0,08–0,12, raio ~300) atrás do cabeçalho.
- **Tipografia**: títulos grandes `.system(size: 34, weight: .bold)` com
  `tracking(-0.6)`; números `.rounded` semibold `monospacedDigit`;
  **rótulos em versalete**: 11 pt semibold, MAIÚSCULAS, `tracking(1.4)`,
  cor secundária ("HOJE", "SÉRIE", "DESCANSO", "GRUPOS").
- **Forma**: cantos 24 (`.continuous`), grade de 8 pt, margem lateral 20,
  borda de 0,5 pt da linha fina em todo cartão, sem sombras pesadas.
- **Movimento**: molas (`.spring(response: 0.35, dampingFraction: 0.8)`),
  `contentTransition(.numericText())` nos números, `sensoryFeedback` nos
  toques importantes, cartões encolhem a 0,97 ao apertar.
- **Barra de abas própria**, flutuante: cápsula com `.ultraThinMaterial`
  sobre o escuro, ícones; a aba ativa ganha uma pílula dourada atrás
  (`matchedGeometryEffect`) e o nome ao lado do ícone. Some na tela do
  exercício e na conversa (use `.toolbar(.hidden, for: .tabBar)` no padrão
  e a barra própria por cima, ou um `ZStack` com seleção — escolha um jeito
  que funcione com `NavigationStack` em cada aba).

## Parte 2 — Telas
1. **Início**: versalete com a data ("QUINTA, 18 DEZ") + "Bom dia,
   Mauricio" (nome do perfil; sem nome → "Bom dia"). **Cartão "Sua semana"**:
   7 barras (Seg…Dom) com Swift Charts (`BarMark`, cantos arredondados,
   ouro nos dias com treino, linha fina nos vazios, hoje marcado) e, à
   direita, o número grande de dias seguidos com `flame.fill` em ouro.
   Embaixo, 3 colunas: Exercícios · Séries · Tempo de hoje. Depois a busca
   (cartão com lupa) e "GRUPOS" com a grade 2 colunas: cartão 124 pt, ícone
   num quadradinho 40 pt (cor do grupo a 16 %), nome 17 semibold, "12
   exercícios" secundário, e o símbolo do grupo **enorme e quase
   transparente** (opacidade 0,06) saindo pelo canto inferior direito.
2. **Lista do grupo**: título grande, chips de equipamento (selecionado =
   ouro com texto escuro), linhas em cartão: quadradinho do grupo, nome,
   "3 × 8–12 · Barra · Intermediário"; à direita um ✓ em círculo dourado se
   feito hoje, senão chevron discreto.
3. **Exercício** (o mais importante):
   - Barra superior leve: voltar, nome pequeno no centro, `info.circle` e `…`.
   - Nome grande + linha de músculos em texto secundário (sem chips).
   - **Anel 280 pt**: trilho branco 6 %; **em série** o anel mostra o
     progresso das séries feitas (ex.: 1/4 = 25 %) e no meio "SÉRIE"
     (versalete) + "2" enorme (72 pt rounded) + "de 4"; **em descanso** o
     anel é a contagem regressiva com brilho dourado (sombra ouro 50 %, raio
     12), no meio "DESCANSO" + "0:42" enorme. `−15` / `Pular` / `+15` como
     três botões circulares de vidro (`.ultraThinMaterial`) logo abaixo.
   - **Registro sem teclado**: dois cartões lado a lado — "REPS" com − 10 +
     e "PESO" com − 40 kg + (passo 2,5 kg; toque longo acelera). Tocar no
     número abre o teclado se quiser digitar.
   - Pílulas numeradas das séries (feita = ouro com número escuro; atual =
     contorno ouro pulsando; futura = contorno fraco) com − / + discretos.
   - **Botão principal** 60 pt de altura, largura toda, degradê ouro, texto
     escuro semibold 18 com `checkmark`: "Concluir série 2".
4. **Realizado**: fundo com explosão radial dourada suave; medalha (círculo
   com degradê ouro, `checkmark` escuro grande, anel externo fino), entrada
   com mola + confete discreto; "Exercício realizado" e o nome; grade 2×2 de
   números (Séries, Repetições, Volume, Tempo) em cartões; botão "Concluir"
   ouro e "Mais uma série" de texto.
5. **Histórico**: cabeçalho com o resumo do mês (exercícios, séries,
   volume); dias com uma **linha do tempo** à esquerda (ponto dourado por
   dia, linha fina ligando), "Hoje"/"Ontem"/data em versalete e os cartões
   dos exercícios.
6. **Personal (lista)**: cabeçalho com moeda dourada "P" (círculo ouro com
   letra escura) + "Personal LibertyX" + "Treino e nutrição"; botão "Nova
   conversa"; cartões das conversas.
7. **Conversa**: barra com a moeda e "Personal LibertyX", subtítulo
   "pensando…" enquanto responde; balões: usuário em ouro (texto escuro,
   canto 20 com o canto de baixo à direita 6), Personal no cartão elevado
   (canto de baixo à esquerda 6); campo de mensagem numa cápsula de vidro
   flutuante com botão circular dourado de enviar.
8. **Perfil e Ajustes**: listas com fundo próprio
   (`scrollContentBackground(.hidden)`), linhas em cartões arredondados,
   ícones em quadradinhos coloridos (estilo Ajustes do iOS, cores sóbrias).

Mantenha o funcionamento de tudo (sessão, histórico, chat, perfil).
Arquivos ≤ ~200 linhas; componentes reutilizáveis em `App/Sources/Tema/`
(`Versalete`, `CartaoLX`, `BotaoOuro`, `AnelLX`, `BarraDeAbas`,
`QuadradoDeIcone`…). Textos com acento. O App não compila aqui: revise
cada API do iOS 17 (Swift Charts existe no iOS 17).
`ferramentas/testar.sh` passando. Entrega: `tarefas/016-relatorio.md`.
