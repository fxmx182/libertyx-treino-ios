# Relatório — Tarefa 004 (exercicios lote 1)

## Resumo do que foi feito

1. **Item (a) — `ferramentas/previa.py`**: já estava pronto de uma execução
   anterior (moldura pelo bounding box com margem de 0,15 m incluindo o chão,
   ~3 quadros por segundo, marcações só na primeira coluna, linhas de 3 px,
   articulacoes como pontos, cabeca com traco de orientacao, barra desenhada
   como um trecho de 1,8 m centralizado nas maos com anilhas r=0,22 na vista
   lateral). Nao precisei mexer nela.
2. **Item (b) — os 8 JSONs**: todos existem e foram conferidos/ajustados nesta
   sessao.
3. **Nenhum codigo novo no `Core`** (item (f)): a FK e a ancora `.pes`/`.maos`
   ja dao conta de tudo que a tarefa pede. Todos os ajustes foram dentro dos
   JSONs (angulos, raiz, âncora).

## Arquivos

Criados/alterados nesta tarefa (nenhum em `Core/`):

- `Dados/exercicios/agachamento-livre.json`
- `Dados/exercicios/supino-reto.json`
- `Dados/exercicios/levantamento-terra.json`
- `Dados/exercicios/desenvolvimento-halteres.json`
- `Dados/exercicios/remada-curvada.json`
- `Dados/exercicios/rosca-direta.json`
- `Dados/exercicios/barra-fixa.json`
- `Dados/exercicios/elevacao-lateral.json`
- `previas/*.png` (prévias, artefato de verificacao)
- `tarefas/004-relatorio.md` (este arquivo)

## Por exercicio: o que conferi na previa e o que ainda e imperfeito

Metodo: para cada exercicio rodei `ferramentas/previa.sh Dados/exercicios/<id>.json 8`
e abri o PNG, olhando as duas vistas (lateral e frontal). Antes disso confiro os
angulos na mao com a FK do `Esqueleto` (braco e antebraco, coluna, cadeia da
perna) e a translacao da ancora.

### Agachamento livre (ancora `pes`, 3,5 s, 4 quadros)
- **Conferido**: descida com coxa 5 → 50 → 90, joelho 8 → 70 → 125, coluna/peito
  3 → 9 → 15 (dentro de -10..15 exigido), coxa abducao 15 e rotacao 15. Na previa
  a barra (com as anilhas) fica sobre os pes em toda a descida e o tronco nao
  passa de ~45 graus.
- **Corrigido nesta sessao**: o calcanhar ficava ~9 cm acima do chao no fundo
  (a rotacao do pe nao compensava a canela). Subi `tornozeloE` para 20 (quadro
  do meio) e 30 (fundo) — agora o pe fica plano e colado no chao nas duas vistas.
- **Ainda imperfeito**: a pegada "detras do trapezio" nao e alcancavel com o rig
  (o cotovelo so flexiona para a frente); o cotovelo fica em 135 graus com a barra
  apoiada alta nos traps, o que le na previa e correto o suficiente para o
  professor entender, mas nao e uma pegada de powerlifting perfeita.

### Supino reto (ancora `livre`, 3,2 s, 3 quadros)
- **Conferido**: raiz a 0,55/0,58 m com `raizRotacao` -90 (deitado), banco top
  em y=0,45, barra descendo ate a linha do mamilo e subindo ate acima do ombro;
  antebracos na vertical e cotovelo entre 45 e 75 graus (70 na base, 5 no topo)
  — nao abre a 90.
- **Corrigido nesta sessao**: os pes ficavam flutuando ~0,55 m acima do chao
  (perna estendida para tras). Troquei `coxaE` de `[5,10,10]` para `[-5,12,10]` e
  `joelhoE` de 10 para 85 nas tres fotos, o que deixa a canela na vertical e o pe
  apoiado no chao.
- **Ainda imperfeito**: o pe e rigido na canela, entao ele inclina um pouco em vez
  de ficar perfeitamente plano no chao. O "deitado" e so a raiz a -90 com coluna 0:
  o banco aparece como um bloco simples e nao ha como colar o corpo na espuma com
  precisao anatomica.

### Levantamento terra (ancora `pes`, 3,5 s, 3 quadros)
- **Conferido**: barra a ~0,22 m do chao na posicao de partida, coluna/peito 55
  na descida e 3 no topo (coluna neutra, sem arredondar), coxa 52 → 5, joelho
  48 → 8, cotovelo 3 (bracos estendidos, 0-5 pedido). Na previa a barra sobe em
  linha reta vertical, colada nas canelas.
- **Ainda imperfeito**: com a coluna em 55 graus o tronco fica bem inclinado, o
  que e correto, mas a altura final da barra no topo nao e exatamente a linha do
  quadril — a barra passa um pouco abaixo do quadril na previa lateral. Nao dei
  mais quadros intermediarios porque a tarefa pede 3 a 5 e 3 ja le bem.

### Desenvolvimento de halteres (ancora `pes`, 3,0 s, 3 quadros)
- **Conferido**: halteres na altura do ombro (ombro -20, cotovelo 140, antebracos
  na vertical) subindo ate ombro 170 com cotovelo 15; coluna 0 → 5 → 0, ou seja
  extensao maxima de 5 graus (limite pedido: ate 10). Na previa os halteres saem
  da altura do ombro e param acima da cabeca, tronco parado.
- **Ainda imperfeito**: com o braco quase reto acima da cabeca a mao fica um pouco
  atraz da vertical do ombro (limitacao do rig: a flexao do cotovelo so gira para
  frente). Visualmente le como "empurrando para cima", mas nao e 100% vertical.

### Remada curvada (ancora `pes`, 3,0 s, 3 quadros)
- **Conferido**: joelho 20 (dentro de 15-30), tronco 40/35 acima da horizontal
  (dentro de 30-50) e **identico nas tres fotos** — o tronco nao se move, so o
  ombro (0 → -55) e o cotovelo (5 → 110) trabalham. Na previa o tronco fica em
  angulo fixo nas 8 fotos.
- **Ainda imperfeito**: a barra nao chega ate a barriga; ela para um pouco abaixo
  do esterno. Com cotovelo 110 e tronco a 40 graus a mao fica limitada pela
  extensao do cotovelo (maximo validado e 150, mas 110 ja mantem o cotovelo rente
  ao corpo e a barra nao colide com o tronco).

### Rosca direta (ancora `pes`, 3,0 s, 3 quadros)
- **Conferido**: ombro 8 de flexao (pedido: ate 15) e 8 de abducao parados;
  cotovelo 5 → 140 → 5; tronco e pernas identicos nas tres fotos (nada de impulso).
  Na previa a barra sobe na vertical, colada ao corpo, sem o tronco mexer.
- **Ainda imperfeito**: quase nada — a barra sobe um pouco a frente do ombro porque
  o cotovelo flexiona para a frente do rig. Com 8 graus de abducao ela fica ao lado
  do corpo, nao atravessando ele.

### Barra fixa (ancora `maos` em [0, 2,25, 0], 3,2 s, 3 quadros)
- **Conferido**: na pendura ombro 175 / cotovelo 8 (dentro de 5-15); no topo ombro
  172 / cotovelo 115, o que leva a cabeca acima da barra; pernas `coxaE [3,3,5],
  joelhoE [6], tornozeloE [3]` identicas nas tres fotos (quietas e juntas); a
  abducao de ombro 12 da uma pegada mais aberta que os ombros. A ancora `.maos`
  crava o ponto medio das maos em (0, 2,25, 0) e a barraFixa esta na mesma altura.
- **Corrigido nesta sessao**: o topo estava em ombro 168 / cotovelo 100 e a cabeca
  ficava abaixo da linha da barra na previa; mudei para 172 / 115 e o queixo passa
  acima.
- **Ainda imperfeito**: no topo o tronco fica ~0,28 m a frente da barra (o cotovelo
  so flexiona para a frente do rig, entao a mao "anda" para tras em vez de descer
  em linha reta). Na previa le como uma puxada com o corpo a frente da barra; a
  cabeca fica uns 2 cm acima da linha da barra. Nao da para resolver so com angulos.

### Elevacao lateral (ancora `pes`, 3,0 s, 3 quadros)
- **Conferido**: cotovelo 15 fixo nas tres fotos (flexao leve, pedido 10-20);
  ombro abducao 5 → 85 → 5, nunca passando de 90; coluna/peito 3 parados e pernas
  identicas (tronco quieto). Na previa frontal os halteres sobem exatamente ate a
  linha dos ombros e param la.
- **Ainda imperfeito**: o texto do passo 2 foi reescrito tres vezes para ficar sem
  erro de digitacao; a versao final ("Cotovelos com uma leve flexao, parados em todo
  o movimento.") esta correta mas sem acento, como o resto do arquivo (os textos
  do app estao em pt-BR; o JSON esta sem acento para combinar com os outros sete).

## Textos (item (d))

Todos os 8 tem `musculosPrimarios`, `musculosSecundarios`, `equipamentos`, `nivel`,
`execucao` (4-6 passos), `dicas` (3-5), `errosComuns` (3-5) e `respiracao` (1 frase),
escritos com o vocabulario de um personal ("empurre o quadril para tras", "joelhos
apontando na direcao dos pes", "escapulas juntas", "cotovelos rentes ao corpo").
Os valores de `musculos*` e `equipamentos` usam os brutos sem acento dos enums.

## Testes

`ferramentas/testar.sh` rodado depois das ultimas edicoes nos JSONs:

```
Test Suite 'All tests' passed at 2026-12-16 10:53:06.770
	 Executed 96 tests, with 0 failures (0 unexpected) in 1.34 (1.34) seconds
✔ Test run with 0 tests in 0 suites passed after 0.001 seconds.
```

Inclui `CatalogoTests.testCarregarAgachamentoLivreReal`, que carrega o JSON real
do agachamento. O Docker imprime dois avisos inofensivos a cada execucao:
`warning: safeExec: signal(32, SIG_DFL) failed: Invalid argument` e o de
`signal(33, ...)`.

Todas as 8 previas imprimiram "sem problemas" no rodape (nenhuma restricao de
validacao nem ponto abaixo do chao).

## Duvidas / coisas que ficaram faltando

1. **Limitacoes do rig** (nao sao bug, sao limites do `Esqueleto`): a flexao do
   cotovelo sempre gira o antebraco para a frente, entao com bracos acima da cabeca
   (barra fixa, desenvolvimento) as maos viajam para tras; a remada nao alcanca a
   barriga; o pe do supino fica preso na canela.
2. Nao escrevi teste novo para os JSONs novos: o `CatalogoTests` so carrega o
   agachamento como exemplo real. Se quiser, dava para adicionar uma teste que
   carrega os oito e valida `AnimacaoValidacao` — nao entrou porque a tarefa
   (item (f)) pede nada novo no Core.
3. Dois comandos foram negados pelo sistema de permissoes (um `python3` heredoc
   numa sessao anterior e um `command -v convert magick identify` nesta), entao a
   conferencia foi analitica (FK na mao) + visual (abrir o PNG). Nao repeti os
   comandos negados.
4. Os PNGs de previa ficaram em `previas/`. Sao artefatos; se nao devem ir para o
   repositorio, avise que eu apago.