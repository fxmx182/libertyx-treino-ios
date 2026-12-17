# Relatório — Tarefa 016: redesenho premium

## O que fiz

### Parte 0 — modo captura
`-captura <nome>` abre uma tela pronta com dados de mentirinha, sem tocar no
disco e sem pedir permissão de notificação.

- `App/Sources/Captura/ModoCaptura.swift`: lê `UserDefaults.standard.string(forKey:
  "captura")`, lista as 10 telas (`inicio`, `grupo`, `exercicio-serie`,
  `exercicio-descanso`, `realizado`, `historico`, `personal`, `conversa`, `perfil`,
  `ajustes`), diz a aba de cada uma e injeta os stores de demonstração
  (`historicoStore()`, `preferenciasStore()`, `conversasStore()`, `perfilStore()`),
  a sessão pronta (`sessao()`), o exercício do catálogo (`exercicio(_:)`),
  `mostraRealizado`, `grupoDaCaptura`, `conversaDaCaptura` e `mostraPerfil`.
  Nome que não existe dá `nil` (o app abre normal).
- `App/Sources/Captura/DadosDeDemonstracao.swift`: supino reto, 4 séries, 10 reps,
  40 kg; descanso com a série concluída há 18 s (60 s de descanso → 0:42 sobrando);
  realizado com 4 séries/40 reps/1.600 kg/6:12; histórico em 5 dos últimos 7 dias
  (3 seguidos até hoje); perfil Mauricio, 80 kg, 175 cm, hipertrofia; 3 conversas,
  a aberta com 4 mensagens (a última do Personal com lista e negrito); ajustes com
  descanso 60 s e 4 séries.
- Os stores ganham um segundo `init(demonstracao:)` que guarda `emMemoria = true`
  (`HistoricoStore`, `PreferenciasStore`, `PerfilStore`, `ConversasStore`), então
  `carregar()` e `salvar()` viram nada. `NotificacaoDeDescanso.pedirPermissao()` e
  `agendar()` saem quando `ModoCaptura.estaLigado`.
- A rota inicial vem do `TreinoApp` (`rotasDaCaptura()`), que também é quem
  injeta os stores: nenhuma tela tem `if captura`.

### Parte 1 — sistema visual (`App/Sources/Tema/`)
- `Tema.swift`: fundo `#0B0907`, cartão `#16120D`, elevado `#1F1913`, linha fina
  branca 6 % (`tracoBorda` 0,5), textos `#F5EFE6`/`#9C8F7D`/`#5E5548`, ouro
  `#F5B700` com degradê `#FFE08A → #F5B700 → #C98A0B`, `sobreOuro`, canto 24
  `.continuous`, `cantoPequeno` 14, grade 8, margem 20, mola
  `.spring(response: 0.35, dampingFraction: 0.8)`, escala 0,97 ao apertar.
- `Tipografia.swift`: `TituloGrande` (34 bold, tracking −0,6), `Versalete`
  (11 semibold, MAIÚSCULAS, tracking 1,4) e `NumeroGrande` (rounded semibold,
  `monospacedDigit`, `contentTransition(.numericText())`).
- `CartaoLX.swift` (`cartaoLX()`/`cartaoElevadoLX()`/`cartaozinho`, `CartaoTocavel`
  que encolhe a 0,97 na mola, `LinhaDeLista`), `BotaoOuro.swift` (`BotaoOuro`,
  `BotaoDeTexto`, `BotaoDeContorno`, `BotaoCircularDeVidro`, `BotaoDeIcone`),
  `Chip.swift`, `AnelLX.swift`, `Brilho.swift`, `QuadradoDeIcone.swift`,
  `GrupoVisual.swift` (cores dos grupos dessaturadas), `BarraDeAbas.swift`
  (cápsula `.ultraThinMaterial`, pílula dourada com `matchedGeometryEffect`,
  `sensoryFeedback` ao trocar de aba).
- `Tema/Estilos.swift` e `CartaoDeHoje.swift` ficaram **vazios** (os estilos
  antigos foram substituídos; cada um tem uma nota dizendo para onde foram).

**Como a barra de abas se encaixa no `NavigationStack`** (a tarefa deixava
escolher): em vez de `TabView` + `.toolbar(.hidden, for: .tabBar)`, o `TreinoApp`
é um `ZStack` com quatro `NavigationStack`, cada um com seu próprio
`NavigationPath`, e a `BarraDeAbas` por cima. A barra só aparece quando a rota da
aba ativa está vazia — então some sozinha na conversa, na lista do grupo e no
perfil. A tela do exercício vem por `fullScreenCover`, que cobre a barra.

### Parte 2 — as 8 telas
1. **Início** (`InicioView.swift`): versalete com a data + "Bom dia, <nome>",
   `CartaoDeSemana.swift` (Swift Charts `BarMark`, 7 dias, ouro nos treinados,
   `flame.fill` + dias seguidos, 3 colunas), busca em cartão e grade 2 colunas de
   `CartaoDeGrupo.swift` (124 pt, quadradinho 40 pt, `SimboloDeMarca` enorme a 6 %).
2. **Lista do grupo** (`ListaDoGrupoView.swift`, `LinhaDeExercicio.swift`): título
   grande, chips de equipamento (selecionado = ouro com texto escuro), linhas em
   cartão, ✓ dourado se feito hoje.
3. **Exercício** (`Exercicio/*`): barra de topo leve (voltar, nome, `info.circle`,
   `…`), `CabecalhoDoExercicio`, `AnelDoExercicio` (280 pt; em série = progresso
   das séries + "SÉRIE"/"2"/"de 4"; em descanso = contagem com sombra de ouro),
   `BotoesDeDescanso` (−15 / Pular / +15 de vidro), `FileiraDeSeries` (pílulas),
   `CampoDeRegistro` (dois cartões sem teclado, passo 2,5 kg, toque longo
   acelera, tocar no número abre o teclado), botão principal de 60 pt em degradê.
4. **Realizado** (`TelaRealizado.swift`, `Confete.swift`): explosão radial, medalha
   entrando na mola, confete em `Canvas`, grade 2×2, "Concluir" ouro e "Mais uma
   série" de texto.
5. **Histórico** (`HistoricoView.swift`): resumo do mês, linha do tempo à esquerda
   (ponto dourado + linha fina), "Hoje"/"Ontem"/data em versalete.
6. **Personal** (`ConversasView.swift`): moeda dourada "P", "Personal LibertyX",
   "Treino e nutrição", "Nova conversa", cartões. O `List` ficou com fundo
   escondido para manter o `swipeActions` de apagar.
7. **Conversa** (`ChatView.swift`, `BalaoDoChat`, `CampoDeMensagem`, `PontinhosDoChat`,
   `AvisoDoChat`, `BalaoDeErro`): usuário em ouro com o canto de baixo à direita 6,
   Personal no cartão elevado com o canto de baixo à esquerda 6, campo em cápsula
   de vidro com botão circular dourado; o envio, o "parar" e o fluxo do servidor
   estão intactos.
8. **Perfil e Ajustes** (`PerfilView.swift`, `CamposDoPerfil.swift`,
   `AjustesView.swift`, `ConviteDoPerfil.swift`): cartões com hairline, ícones em
   quadradinhos sóbrios, toggles com tint de ouro.

`DetalheExercicioView.swift` e `CartaoDeSemana.swift` vieram junto (o cartão da
semana estava sem padding interno; ganhou `Tema.grade * 2`).

Nada de lógica nova no `Core`: as mudanças são todas no `App` (o `Core` continua
com Foundation só).

## Arquivos

Criados: `App/Sources/Captura/ModoCaptura.swift`, `App/Sources/Captura/DadosDeDemonstracao.swift`,
`App/Sources/Tema/{Tipografia,CartaoLX,BotaoOuro,AnelLX,Brilho,QuadradoDeIcone,GrupoVisual,BarraDeAbas}.swift`,
`App/Sources/CartaoDeSemana.swift`.

Alterados: `Tema/Tema.swift`, `Tema/Chip.swift`, `TreinoApp.swift`,
`InicioView.swift`, `CartaoDeGrupo.swift`, `ListaDoGrupoView.swift`,
`LinhaDeExercicio.swift`, `HistoricoView.swift`, `AjustesView.swift`,
`DetalheExercicioView.swift`, `CartaoDeHoje.swift` (esvaziado), `Tema/Estilos.swift`
(esvaziado), `Formatacao.swift`, `HistoricoStore.swift`, `PreferenciasStore.swift`,
`Personal/{PerfilStore,ConversasStore}.swift`, `Exercicio/{ExercicioView,AcoesDoExercicio,
AnelDoExercicio,CabecalhoDoExercicio,FileiraDeSeries,CampoDeRegistro,BotoesDeDescanso,
TelaRealizado,Confete,NotificacaoDeDescanso,Avisos}.swift`,
`Personal/{ConversasView,ChatView,BalaoDoChat,CampoDeMensagem,PontinhosDoChat,
AvisoDoChat,BalaoDeErro,ConviteDoPerfil,PerfilView,CamposDoPerfil}.swift`.

## Testes

`ferramentas/testar.sh` (roda o `Core` no Docker; o `App` não compila aqui):

```
Build complete! (0.52 secs)
Test Suite 'Debug-linux-x86_64.xctest' passed at 2026-12-17 21:06:15.895
	 Executed 270 tests, with 0 failures (0 unexpected) in 2.077 (2.077) seconds
Test Suite 'All tests' passed at 2026-12-17 21:06:15.895
	 Executed 270 tests, with 0 failures (0 unexpected) in 2.077 (2.077) seconds
```

Tudo passando. Nenhum teste foi alterado.

## O que eu não consegui verificar (honesto)

- **O `App` não compila aqui.** Revisei à mão cada chamada: rótulos de argumentos
  contra a declaração (todas as views do `Exercicio`, `AnelLX`, `AnelDoExercicio`,
  `TelaRealizado`, `BarraDeAbas`, os stores), os tipos do `Core` (`SessaoDeExercicio.Fase`
  em `emSerie`/`descansando`/`realizado`, `ResumoDoExercicio`, `SugestaoDeSeries.daSessao`,
  `RegistroDeExercicio`, `PreferenciasDeTreino`, `GrupoDoApp`, `PerfilDoAluno`,
  `Conversa`), `private` entre arquivos (os estados que `AcoesDoExercicio.swift`
  mexe são `internal`) e nomes repetidos (nenhuma duplicação de tipos públicos;
  os três `extension View` têm métodos distintos: `cartaoLX()`, `fundoDeTela()`,
  `campo()`). Isso é inspeção, não compilação — só o CI do macOS prova.
- **O anel do descanso na captura sai 0:36, não 0:42.** A sessão é montada como a
  tarefa pede (série concluída há 18 s de 60 s), mas o descanso conta de verdade e
  a CI tira a captura ~6 s depois do app abrir. Para a captura mostrar 0:42
  exatamente seria preciso montar a sessão com 48 s sobrando, o que fugiria do
  roteiro da tarefa. Deixei como está e aviso aqui.
- **Três arquivos passaram um pouco dos ~200**: `HistoricoView.swift` (226),
  `ConversasView.swift` (222), `PerfilView.swift` (212) e `ExercicioView.swift`
  (206). Dividi o que dava (`AcoesDoExercicio.swift`, `CamposDoPerfil.swift`); o
  resto é código de tela que fica pior picado. Posso separar se quiser.
- **Não rodei o app nem a CI**: as capturas (e, portanto, o resultado visual do
  redesenho) ainda não foram vistas por mim.

## Dúvidas

- As cores dos grupos ficaram bem apagadas de propósito (o ouro é o único
  destaque); na prática os cartões podem ficar sem identidade. Se ficar ruim,
  dá para subir a saturação em `GrupoVisual.swift` sem tocar nas telas.
- O cartão "Sua semana" usa `BarMark` por dia com o eixo desligado; os números
  vêm das três colunas embaixo. Se preferir eixo com letras, é trocar
  `.chartXAxis(.hidden)`.