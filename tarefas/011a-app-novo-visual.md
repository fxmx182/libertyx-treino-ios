# Tarefa 011a — App: visual novo, sem avatar, navegação por grupo

Pré-requisito: 010 (sessão/histórico/preferências no Core) e 010b (catálogo).
O dono quer o app **simples, funcional e com design criativo**. O avatar sai.

## 1. Tirar o avatar do app
- Apague de `App/Sources`: `HumanoView`, `HumanoCena`, `HumanoObjetos`,
  `MatrizDoCore`, `AvatarCena`, `AvatarObjetos`, `AvatarTronco`, `AvatarView`
  e o que só eles usavam.
- `project.yml`: tire `App/Resources/Avatar.scnassets` e `App/Resources/Animacoes`
  das `sources` (os arquivos ficam no disco; só não vão no app).
- `Ajustes`: tire o seletor Mulher/Homem.
(O Core de avatar e os testes dele ficam como estão.)

## 2. Identidade visual (família LibertyX: preto-marrom e ouro)
`App/Sources/Tema/Tema.swift` — um lugar só para cores, gradientes e estilos:
- Fundo: quase preto quente (#14100B → #1E1710 em degradê vertical sutil).
- Superfície (cartões): #231B12 com borda 1 pt de ouro a 15 %.
- Ouro: degradê #FFE08A → #F5B700 → #C98A0B (o mesmo do ícone). Texto
  sobre ouro: #1A1208.
- Texto: branco 95 % / secundário bege #BFAF95.
- Números (timer, séries, kg): `.fontDesign(.rounded)` e `.monospacedDigit()`.
- Cantos 20 pt, sombras suaves, `.preferredColorScheme(.dark)` no app todo.
- `BotaoOuro` (ButtonStyle): cápsula com o degradê, leve brilho, escala 0,96
  ao apertar, `sensoryFeedback(.impact)`.
- Cor de acento do sistema (`.tint`) = ouro.
- Uma cor por grupo muscular para os ícones dos cartões (tons quentes/frios
  que combinem com o ouro), e um SF Symbol por grupo (ex.: peito
  `figure.strengthtraining.traditional`, costas `figure.rower`, pernas
  `figure.step.training`, abdômen `figure.core.training`, cardio
  `figure.highintensity.intervaltraining`, braços `dumbbell.fill`…). Confira
  que cada símbolo existe no iOS 17.

## 3. Abas (iOS 17: `TabView` + `.tabItem`)
1. **Treinar** (`InicioView`):
   - Cabeçalho grande: saudação pela hora ("Bom dia", "Boa tarde", "Boa
     noite") + data por extenso em pt-BR.
   - Cartão "Hoje" em ouro: exercícios realizados hoje, séries, tempo
     total, e a chama 🔥 com `diasSeguidos` ("3 dias seguidos").
   - Campo de busca que filtra o catálogo inteiro.
   - Grade 2 colunas de **cartões por grupo** (Peito, Costas, Ombros, Bíceps,
     Tríceps, Pernas (quadríceps+posteriores+adutores/abdutores), Glúteos,
     Panturrilhas, Abdômen (abdômen+oblíquos+lombar), Antebraço/Trapézio,
     Corpo inteiro): ícone colorido, nome, "12 exercícios".
     "Corpo inteiro" não tem `GrupoMuscular`: use a lista fixa de ids
     `burpee`, `polichinelo`, `corda-naval`, `mountain-climber`,
     `kettlebell-swing` (eles saem dos outros grupos do app).
     Esse agrupamento de "Pernas" etc. fica no Core
     (`Catalogo/GrupoDoApp.swift`, enum com os `GrupoMuscular` de cada um),
     com teste de que todo exercício cai em algum grupo.
2. **Histórico** (`HistoricoView`): dias (mais novo primeiro) com os
   exercícios feitos: nome, "4 séries · 40 reps · 1.200 kg", hora. Vazio →
   ilustração com SF Symbol e "Seu primeiro treino aparece aqui".
3. **Ajustes**: descanso padrão (Stepper 15 em 15 s, 15–300, padrão 60 s,
   mostrando "1:00"), séries padrão ("Do exercício" ou 1–10), som, vibração,
   versão e build. Salvos em `@AppStorage` ou num JSON — escolha um e seja
   consistente.

## 4. Lista do grupo (`ListaDoGrupoView`)
Linhas em cartão: nome, chips de equipamento, "3 × 8–12", um ✓ dourado se
foi feito hoje. Filtro por equipamento em chips roláveis no topo.
Tocar abre `ExercicioView` — nesta tarefa pode ser a tela de detalhe atual
sem avatar; a 011b faz a tela de execução.

## 5. Dados do app
`HistoricoStore` (@Observable): carrega/salva o `Historico` do Core em
`Application Support/historico.json` (crie a pasta). Erro de leitura não
pode travar o app (começa vazio e guarda o arquivo ruim como `.bak`).

Arquivos ≤ ~200 linhas. O App não compila aqui: revise com cuidado cada API
(iOS 17). `ferramentas/testar.sh` passando.
Entrega: `tarefas/011a-relatorio.md`.
