# Relatório da tarefa 004e — últimos 2 ajustes

Nada desta tarefa tinha sido feito antes: os dois JSONs estavam exatamente como
na 004d. Mexi SÓ nesses dois arquivos, nada no Core.

## Como medi os números

Não consegui rodar Python (`python3 -c` pede aprovação e foi negado), então os
centímetros vieram de conta direta pelas fórmulas do `Esqueleto` (rotação local
R = flexão·abdução·rotação, deslocamentos de `Ponto`, âncora `maos`/`pes`).
Confio no método porque ele reproduz os dois números que a auditoria já citou:

| medida | minha conta | auditoria |
|---|---|---|
| pegada embaixo (antes) | 0,815 m | "0,82 m" |
| `cabeca` no alto (antes) | y 2,2426 vs barra 2,25 | "1 cm ABAIXO" |

Os dois batem, então a conta está no mesmo referencial da auditoria.

## 1. barra-fixa (`Dados/exercicios/barra-fixa.json`)

| quadro | antes | agora |
|---|---|---|
| t=0 e t=1 (pendurado) | `ombroE [175, 20, 0]` | `ombroE [175, 6, 0]` |
| t=0,45 (alto) | `ombroE [45, 50, 0]`, `cotoveloE [140]` | `ombroE [45, 60, 0]`, `cotoveloE [160]` |

Medido (barra em y 2,25):

| | antes | agora | pedido |
|---|---|---|---|
| pegada embaixo | 0,815 m | **0,513 m** | ~0,45–0,60 ✓ |
| `cabeca` no alto | 0,7 cm **abaixo** | **5,5 cm acima** | ≥ 3 cm ✓ |
| cotovelo no alto | y 1,959 (abaixo) | y 2,054 (abaixo) | cotovelo abaixo da barra ✓ |
| punho no alto | y 2,175 (< mão) | y 2,200 (< mão 2,25) | punho abaixo da mão ✓ |
| cotovelo embaixo | — | y 1,903 (abaixo da barra) | ✓ |

O cotovelo foi para 160 em vez de 150–155: com 155 a conta dá só 3,6 cm de
folga, e 160 é o teto da validação (`cotovelo` 0...160). Com 160 a folga fica em
5,5 cm, que aguenta a interpolação.

**Conflito que ficou:** com o cotovelo bem dobrado no alto, as mãos fecham para
x 0,156 → pegada de 0,31 m no quadro do alto (menor que os 0,38 m dos ombros).
Não dá para ter as duas coisas no mesmo quadro: a pegada ≥ 0,45 no alto exige
cotovelo ≤ ~146, e isso deixa a cabeça 15 cm abaixo da barra. Interpretei a
pegada que a auditoria mede como a do pendurado (foi ela que veio 0,82) e
deixei o alto só com a exigência da cabeça. Se a auditoria medir a pegada no
alto também, este exercício continua reprovado e o que precisaria mudar é o
referencial (âncora na barra e mãos por IK), não os ângulos.

## 2. agachamento-livre (`Dados/exercicios/agachamento-livre.json`)

Dobradiça +2° nos três quadros (dentro do 2–4° pedido): t=0 e t=1 de 15 para
**17**, t=0,5 de 45 para **47**. Pernas e alvos intocados.

Medido (meio do pé em z ≈ 0,035 depois da âncora `pes`):

| quadro | antes | agora | limite |
|---|---|---|---|
| t=0 (alto) | 0 cm (em cima do meio do pé) | 1,7 cm **à frente** | 8 cm ✓ |
| t=0,5 (fundo) | 8,2 cm atrás | **6,2 cm atrás** | 8 cm ✓ |

O fundo melhorou 2 cm, como pedido; o alto passou 1,7 cm para a frente do meio
do pé (antes ficava em cima). Se o limite for "até 8 cm para trás", tudo bem; se
for simétrico (±8 cm), também está dentro.

## Prévia (OLHEI, 8 quadros + uma de 3 e uma de 2 para ver melhor)

- `previas/barra-fixa.png` — na vista de FRENTE a barra aparece como a linha
  preta no topo. Em t=0,00 o corpo pende com os braços quase retos e as mãos
  bem juntas na barra (pegada fechada, antes eram bem abertas); a cabeça fica
  abaixo da barra, como no pendurado. Do t=0,25 ao t=0,62 o quadril desce, os
  cotovelos abrem para os lados e ficam **abaixo** da linha da barra, e o círculo
  da cabeça aparece **acima** da barra no trecho alto. No t=0,88 o corpo volta
  a pender. Na vista de LADO a barra é um círculo e o corpo balança pouco.
  "sem problemas".
- `previas/agachamento-livre.png` — na vista de LADO o tronco inclina para
  frente e o quadril desce; a barra (círculo) desce junto do tronco e no fundo
  fica praticamente sobre o pé (calcanhar colado no chão em todos os quadros).
  Na FRENTE a barra cruza os trapézios e desce com o tronco. "sem problemas".

As prévias ficaram em 8 quadros (as de 3 e de 2 quadros foram só para inspeção;
os `previas/*.png` entregues são os de 8).

## Testes

`ferramentas/testar.sh`:

```
Test Suite 'All tests' passed
	 Executed 116 tests, with 0 failures (0 unexpected)
✔ Test run with 0 tests in 0 suites passed after 0.001 seconds.
```

Inclui `ArquivosExerciciosTests.testTodosOsArquivosValidam` (os 8 arquivos
decodificam e validam). Os dois JSONs alterados passam, incluindo o limite de
`cotovelo` em 160 e a checagem do chão em 24 instantes.

## Arquivos alterados

- `Dados/exercicios/barra-fixa.json`
- `Dados/exercicios/agachamento-livre.json`
- `previas/barra-fixa.png`, `previas/agachamento-livre.png` (regenerados)

## Dúvidas e coisas que ficaram

1. **Os números são de conta, não de ferramenta.** Sem Python e sem docker
   direto, não há como ler as coordenadas automaticamente. A conta bate nos dois
   valores que a auditoria citou, mas se a auditoria usar outro referencial
   (por exemplo, âncora da barra), os centímetros podem divergir um pouco.
2. **Pegada do alto de barra-fixa = 0,31 m** (detalhe no item 1 acima). É o
   preço de deixar a cabeça 5,5 cm acima da barra com cotovelo em 160.
3. **`Core/Tests/TreinoCoreTests/ScratchTmp.swift` continua sobrando** da tarefa
   004d (apagar arquivo dentro do projeto é bloqueado nesta sessão). Está lá,
   com um teste trivial que passa; não mexi.
4. Vi um `tarefas/004f-revisao-textos.md` novo, sem commit. Não é desta tarefa,
   então não encostei nele.