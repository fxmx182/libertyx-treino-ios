# Relatório 004c — IK geométrica exata, loop corrigido e ajustes finais

## O que foi feito

### Bug 1 — o loop (regressão)

Em `Core/Sources/TreinoCore/Avatar/Animacao.swift`, `trecho(em:)` calculava o
parâmetro do trecho com `fim = i + 1 < quadros.count ? b.t : 1`, mas dividia por
`b.t - a.t`. No trecho de volta (o último), `b.t` é 0, então o denominador ficava
negativo/errado e a pose congelava no último quadro. Agora a divisão é por
`fim - a.t` (com guarda para `fim <= a.t`). Com quadros em t=0 (joelho 0) e
t=0.5 (joelho 100), duração 2 s e `tempo = 1.5` (f = 0.75), a pose volta ao meio
do caminho: joelho 50. O teste `AnimacaoTests.testUltimoQuadroInterpolaDeVoltaAoPrimeiro`
usa exatamente esses números e confere também o alvo (`maoE`) no mesmo trecho.

### Bug 2 — braço por geometria exata

`BracoIK` não faz mais busca numérica: é a solução fechada da tarefa,
determinística, sem iteração. `d = |T−S|` limitado a
`[dMin, L1+L2−0.0001]`, `u = (T−S)/|T−S|` (pole se `|T−S| ≈ 0`),
`a = (L1²−L2²+d²)/(2d)`, `h = sqrt(max(0, L1²−a²))`, `p = polo − (polo·u)u`
normalizado (outro eixo se `p ≈ 0`), `cotovelo = S + u·a + p·h`,
`mao = S + u·d`, `punho = cotovelo + (mao−cotovelo)·(0.26/0.35)`. Só posições.

No `validar()` o limite de flexão do cotovelo passou a **0...160**, o que dá
`distanciaMinima ≈ 0,126 m` — é o que faltava para os alvos do supino e do
desenvolvimento embaixo serem alcançados à risca (na 004b eu tinha que subir a
barra do supino por causa do limite de 150°).

Testes novos: `BracoIKTests` (5: mão a <1 mm do alvo alcançável, alvo longe →
braço reto de 0,64 apontando para ele, alvo perto demais → dMin, cotovelo do lado
do polo, sem NaN com o alvo no ombro) e os 3 casos da auditoria em `AlvosTests`
(âncora `.pes` com alvo no mundo `[0.25,1.30,0.35]`; `dobradica: 40` com alvo no
tronco `[0.42,0.17,−0.08]`; supino e desenvolvimento estendendo o braço).

### Ajustes nos exercícios

Todos os 8 JSONs passam no `validar()` e as 8 prévias imprimem "sem problemas".
Abaixo o que as prévias **MOSTRAM** (12 quadros, vistas lateral e frontal).

**barra-fixa** — barra e `posicaoAncora` de volta a 2,25; cotovelo 8 embaixo e
158 em cima; `raizRotacao` de flexão −12 no quadro do alto. A prévia mostra o
corpo pendurado com os braços bem estendidos (0,638 m) em t=0 e t=0,92 e, em t≈0,5,
o corpo puxado para cima com o cotovelo bem flexionado (braço encurta para
0,153 m) e o ponto `cabeca` em 2,43 — **acima da barra em 2,25**, critério
relativo à barra cumprido. O tronco aparece inclinado para trás só no alto. Os
pés ficam no ar (pendurado), como deve ser.

**supino-reto** — alvo embaixo `(0.28, 0.61, −0.22)` e em cima
`(0.28, 1.13, −0.22)` no mundo, polo do cotovelo `(0.35, −0.45, −0.83)`. A prévia
mostra a barra descendo até a linha do peito e subindo até acima dos ombros.
Embaixo o antebraço fica **exatamente na vertical** (cotovelo (0.28,0.26,−0.22) →
mão (0.28,0.61,−0.22), só y muda) com a mão **0,10 m acima do ponto `peito`**
(0,51), dentro do pedido de 0,08–0,12; em cima o braço estende para 0,638 m. As
mãos ficam exatamente nos alvos (erro < 1 mm).

**desenvolvimento-halteres** — alvo embaixo `[0.32, 0.27, 0.07]` no referencial do
tronco (por fora e um pouco acima do ombro) com o polo para baixo e para fora. A
prévia mostra o halter na altura dos ombros, por fora deles, com o cotovelo
apontando para baixo e o **antebraço na vertical** (cotovelo (0.32,1.17,0.05) →
mão (0.32,1.52,0.05)); a mão fica 0,10 m acima e 0,13 m para fora do ombro. Em
cima os braços estendem para 0,637 m e o halter passa acima da cabeça.

**levantamento-terra** — alvo `(0.23, 0.22, 0.06)` embaixo e `(0.23, 0.78, 0.06)`
em cima (mundo), dobradiça 77→0→77 com coxa 55→0→55 e joelho 55→5→55. A prévia
mostra a barra saindo baixa, sobre o meio do pé, subindo em linha reta vertical
até a altura do quadril e voltando; a coluna aparece reta. Braços **estendidos o
tempo todo**: |mão−ombro| = 0,636–0,640 em todos os quadros. Em cima joelhos 0–5 e
dobradiça 0 (em pé, quadril estendido). Calcanhares no chão (meio do pé em
y = 0,00–0,01) em todos os instantes. **Aviso honesto**: o eixo z do meio das mãos
varia de 0,06 até 0,08 no meio do movimento (2 cm de desvio, não 0) — nesses
instantes o ombro fica a mais de 0,64 m do alvo intermediário, a IK limita o
alcance e a mão fica no ponto mais próximo da linha. O traçado continua uma linha
praticamente vertical (x ≈ 0,22–0,23, z 0,06–0,08).

**agachamento-livre** — alvos no mundo `(0.42, 1.43, 0.06)` e
`(0.42, 1.05, 0.06)`, coxa 90 no fundo, dobradiça 32. A prévia mostra a barra nos
trapézios, o tronco inclinada para a frente pelo quadril com a coluna reta, e a
coxa descendo até **paralela ao chão**: no fundo `coxaE.y = 0,48` e
`joelhoE.y = 0,48` (na altura, não abaixo). A barra fica **sobre o meio do pé em
todos os quadros** (z = 0,06 = z do meio do pé). Calcanhares no chão.

**Os 3 aprovados** (`remada-curvada`, `rosca-direta`, `elevacao-lateral`) não foram
editados. Conferi as prévias: os ciclos fecham igual ao antes (t=0,92 volta quase
na pose de t=0), o bug do loop não os afetava de forma visível.

### DBG do previa

Não havia nada para remover: procurei `DBG` em tudo e a única ocorrência é o
próprio texto da tarefa. A depuração da 004b já tinha sido removida.

## Arquivos criados / alterados

- `Core/Sources/TreinoCore/Avatar/Animacao.swift` — denominador do trecho de volta.
- `Core/Sources/TreinoCore/Avatar/BracoIK.swift` — solução geométrica exata.
- `Core/Sources/TreinoCore/Avatar/AnimacaoValidacao.swift` — cotovelo 0...160.
- `Core/Tests/TreinoCoreTests/AnimacaoTests.swift` — teste do loop com os números da tarefa.
- `Core/Tests/TreinoCoreTests/BracoIKTests.swift` (novo) — 5 testes da IK.
- `Core/Tests/TreinoCoreTests/AlvosTests.swift` — os 3 casos da auditoria.
- `Core/Tests/TreinoCoreTests/DiagnosticoTests.swift` — era depuração temporária;
  reescrevi como `ArquivosExerciciosTests` (os 8 JSONs decodificam e validam).
- `Dados/exercicios/`: barra-fixa, supino-reto, desenvolvimento-halteres,
  levantamento-terra, agachamento-livre.

## Resultado dos testes (`ferramentas/testar.sh`)

```
Test Suite 'All tests' passed
	 Executed 115 tests, with 0 failures (0 unexpected) in 0.259 (0.259) seconds
```

115 testes, 0 falhas (105 da 004b + 10 novos: 5 `BracoIKTests`, 3 casos de
auditoria em `AlvosTests`, 1 do loop em `AnimacaoTests`, 1 `ArquivosExerciciosTests`).
As 8 prévias: "sem problemas".

## Dúvidas / coisas que ficaram faltando

- **Nome do arquivo de teste**: o sandbox bloqueou `rm` e `mv` dentro da pasta do
  projeto, então não consegui apagar `DiagnosticoTests.swift`. Ele continua com o
  nome antigo, mas o conteúdo agora é um teste permanente (`ArquivosExerciciosTests`).
  Se quiser, renomeie para `ArquivosExerciciosTests.swift`.
- **z do levantamento-terra**: 2 cm de desvio no meio do movimento, como explicado
  acima. Para zerar seria preciso o ombro ficar a ≤0,64 m de todo ponto da linha,
  o que exigiria travar a subida do tronco (a barra pararia no chão num trecho).
- **barra-fixa em t≈0,38–0,5**: o ombro passa um pouco da altura da barra
  (2,25–2,27) porque a âncora é as mãos; o corpo sobe e o cotovelo fecha. É o
  comportamento esperado de uma barra fixa, mas vale conferir se ficou bom a olho.
- Não testei o `App/` (só compila no CI do macOS); a lógica está no `Core`.