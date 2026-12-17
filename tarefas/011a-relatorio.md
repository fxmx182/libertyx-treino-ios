# Tarefa 011a — relatório

**App: visual novo, sem avatar, navegação por grupo.**

O que estava pronto antes desta execução: nada da tarefa 011a existia (sem
`Tema/`, sem `GrupoDoApp`, sem `HistoricoStore`). O app ainda tinha as 4 abas
antigas (`Treinar`/`Exercícios`/`Histórico`/`Ajustes`, duas delas
place-holder) e o avatar em toda a tela de detalhe.

## 1. Avatar saiu do app

- `project.yml`: tiraram `App/Resources/Avatar.scnassets` e
  `App/Resources/Animacoes` de `sources` (ficam no disco, fora do app).
- Ajustes: o seletor **Mulher/Homem** (`@AppStorage("corpo")`) acabou junto
  com a tela de Ajustes reescrita.
- O código do avatar no Core (`Humano`, `Avatar`, animações) e os testes dele
  **continuam como estavam** — nada foi mexido lá.

> **Problema honesto:** `rm App/Sources/HumanoView.swift …` foi **bloqueado**
> pelo sandbox ("blocked for security"), nas duas formas que tentei. Pelas
> regras da tarefa (não repetir o comando), em vez de apaguei, esvaziei os
> arquivos para um comentário de 1–2 linhas dizendo que o avatar saiu. O que
> sobrou assim: `HumanoView.swift`, `HumanoCena.swift`, `HumanoObjetos.swift`,
> `MatrizDoCore.swift`, `AvatarCena.swift`, `AvatarObjetos.swift`,
> `AvatarTronco.swift`, `AvatarView.swift` e `ListaExerciciosView.swift` (a
> tela de lista das 4 abas foi substituída pela grade de grupos).
> **Falta:** alguém com permissão de `rm` para deletar esses 9 arquivos.
> Nenhum Swift do app ainda referencia nenhum deles (confiro por busca).

## 2. Tema LibertyX (preto-marrom e ouro)

- `App/Sources/Tema/Tema.swift` — paleta e degradês num lugar só:
  fundo `#14100B → #1E1710` vertical, superfície `#231B12`, borda de ouro a
  15 %, canto 20, sombra; ouro `#FFE08A → #F5B700 → #C98A0B` (o do ícone),
  texto sobre ouro `#1A1208`; texto branco 95 % e bege `#BFAF95`;
  `acento` (o `.tint`) = ouro. Cores por `Color(red:green:blue:)` (sem
  `Color(.sRGB,…)`). Mais `View.fundoDeTela()` e `View.numero()`
  (`.fontDesign(.rounded).monospacedDigit()`) para timer, séries e kg.
- `App/Sources/Tema/Estilos.swift` — `BotaoOuro` (cápsula com o degradê,
  brilho leve, escala 0,96 ao apertar, retorno tátil), `.cartao()`,
  `.cartaoDeOuro()` e `Chip` (filtro).
- `App/Sources/Tema/GrupoVisual.swift` — uma cor e um SF Symbol por cartão.

**Aviso:** os SF Symbols **não dá para conferir aqui** (sem iOS/Xcode). Usei
`figure.strengthtraining.traditional`, `figure.rower`, `figure.arms.open`,
`dumbbell.fill`, `dumbbell`, `figure.step.training`, `figure.pilates`,
`figure.walk`, `figure.core.training`, `figure.strengthtraining.functional`,
`figure.highintensity.intervaltraining`. Se algum não existir no iOS 17, o
app mostra um espaço vazio — trocar a string em `GrupoVisual.simbolo` resolve.

## 3. Abas (Treinar, Histórico, Ajustes)

`TreinoApp.swift` agora tem 3 abas com `.tabItem` + `.tag`, `.tint(Tema.acento)`
e `.preferredColorScheme(.dark)`.

- **Treinar** (`InicioView.swift` + `CartaoDeHoje.swift` + `CartaoDeGrupo.swift`):
  saudação pela hora ("Bom dia"/"Boa tarde"/"Boa noite") e a data por extenso;
  cartão de ouro "Hoje" com exercícios, séries, tempo e a chama
  (🔥 "3 dias seguidos"; sem treino, "treine hoje para começar"); campo de
  busca que filtra o catálogo inteiro; grade de 2 colunas com um cartão por
  grupo (ícone colorido, nome, "12 exercícios").
- **Histórico** (`HistoricoView.swift`): dias do mais novo para o mais antigo,
  com nome, "4 séries · 40 reps · 1.200 kg" e a hora. Vazio: símbolo +
  "Seu primeiro treino aparece aqui".
- **Ajustes** (`AjustesView.swift`): descanso (stepper de 15 s, 15–300,
  mostrando "1:00"), séries ("Do exercício" ou 1–10), som, vibração, versão e
  build. Sem o seletor de corpo.

**Grupos no Core:** `Core/Sources/TreinoCore/Catalogo/GrupoDoApp.swift` com o
enum `GrupoDoApp` (peito, costas, ombros, bíceps, tríceps, pernas, glúteos,
panturrilhas, abdômen, antebraço/trapézio, corpo inteiro), `grupoDo(_:)`,
`exerciciosDo(grupo:)` e `contagemPorGrupo()`. "Corpo inteiro" não tem
`GrupoMuscular`: usa a lista fixa `burpee`, `polichinelo`, `corda-naval`,
`mountain-climber`, `kettlebell-swing` (esses 5 saem dos outros cartões).
Teste novo `GrupoDoAppTests.swift` (7 testes): todo exercício cai num cartão,
cada músculo cai em um único cartão, os 5 cardio ficam em corpo inteiro, as
contagens somam o catálogo, e nenhum exercício de cartão aparece em outro.

## 4. Lista do grupo

`ListaDoGrupoView.swift`: cabeçalho com o ícone colorido, linhas em cartão
(`LinhaDeExercicio.swift` — nome, chips de equipamento, "3 × 8–12", ✓ dourado
se já foi feito hoje) e filtro por equipamento em chips roláveis ("Todos" +
os que aparecem no grupo). A linha é a mesma da busca.

`DetalheExercicioView.swift` reescrito **sem avatar**: cabeçalho com o
sugerido grande, nível, tipo e equipamentos; seções "Como fazer", "Dicas",
"Erros comuns", "Respiração" e "Músculos". A barra de navegação é
re-mostrada aqui (`.toolbar(.visible,…)`), porque as raízes das abas a
escondem. A tela de execução (com séries e descanso) fica para a 011b.

## 5. Dados do app

- `HistoricoStore.swift` (`@Observable`): lê e grava o `Historico` do Core em
  `Application Support/LibertyXTreino/historico.json` (pasta criada na hora).
  Arquivo ilegível **não trava o app**: começa vazio, o arquivo vai para
  `historico.json.bak` e a mensagem fica em `erro`.
- `PreferenciasStore.swift` (`@Observable`): os `PreferenciasDeTreino` do Core
  em JSON na mesma pasta. **Decisão:** tudo em JSON, nenhum `@AppStorage` no
  app — os dois stores seguem o mesmo caminho (`PastasDoApp.criar`).
- `Formatacao.swift`: textos pt-BR (saudação, data, hora, kg com milhar,
  tempo, "1:00", plurais) e `Nivel.nome`.

## Testes

`ferramentas/testar.sh` (rodei por completo, sem `cd` nem pipe):

```
Test Suite 'Debug-linux-x86_64.xctest' passed
	 Executed 211 tests, with 0 failures (0 unexpected) in 2.268 (2.268) seconds
Test Suite 'All tests' passed
	 Executed 211 tests, with 0 failures (0 unexpected) in 2.268 (2.268) seconds
```

GrupoDoAppTests: 7 testes, 0 falhas. Nenhum teste foi apagado ou enfraquecido.

## Dúvidas e o que ficou faltando

1. **O App não compila aqui** (só no CI do macOS). Revisei as APIs à mão e
   fiquei só com API de iOS 16/17 bem estabelecida: `TabView(selection:)` +
   `.tag`, `ContentUnavailableView`, `LazyVGrid`, `.searchable`-free busca
   própria, `sensoryFeedback`, `@Observable`, `Date.FormatStyle`. Detalhes
   que eu evitei de propósito: key path em tupla no `ForEach` (embrulhei em
   `ItemDeGrupo`/`DiaFeito`) e ternário de `ShapeStyle`. Se o CI acusar algo,
   é aí que eu olharia primeiro.
2. **SF Symbols** não conferíveis localmente (item 2 acima).
3. `BotaoOuro` está pronto mas **nenhuma tela usa** ainda — quem usa é a
   011b (a tela de execução). Deixei o estilo no lugar.
4. Os 9 arquivos do avatar/`ListaExerciciosView` continuam no projeto (só
   comentário) por causa do `rm` bloqueado.
5. A busca filtra por nome (ignora acento, no Core). Não filtrei por músculo
   nem por equipamento na busca global — os chips de equipamento existem só na
   lista do grupo.