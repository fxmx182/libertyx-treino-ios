# Tarefa 004 — Primeiro lote de exercícios animados (biomecânica correta)

Depende das tarefas 002 e 003. Crie (ou refaça) 8 arquivos em
`Dados/exercicios/`, um por exercício, no formato `Exercicio` da tarefa 003.
O avatar é o que ensina o usuário: **o movimento tem de mostrar a execução
CORRETA**, como um bom personal trainer demonstraria. Este é o critério mais
importante da tarefa.

## Antes de tudo: melhorar a prévia (`ferramentas/previa.py`)

Hoje o boneco sai minúsculo (eixos fixos de −2 a 2 m). Mude para:
- limites calculados pela caixa que envolve TODOS os pontos e objetos de
  todos os quadros, com 0,15 m de margem, a mesma em todos os quadros da
  linha, e sempre incluindo o chão (y = 0);
- figura maior (cada quadro com ~3 polegadas de altura, dpi 110), sem
  marcas de eixo repetidas (só no primeiro quadro de cada linha);
- linhas mais grossas (3 px), articulações como pontos, e a cabeça com um
  traço curto apontando para onde o rosto olha (de `cabeca` para a frente),
  para dar para ver se o avatar está de frente ou de costas;
- barra desenhada como uma linha de 1,8 m centrada no meio das mãos (não só
  entre as mãos), com um círculo de raio 0,22 m em cada ponta na vista de
  lado só quando estiver de perfil (na vista de lado a anilha aparece como
  círculo em volta do centro da barra).

## Os 8 exercícios

| id | nome | âncora | objetos |
|---|---|---|---|
| agachamento-livre | Agachamento livre | pes | barra em [maoE, maoD] apoiada no trapézio |
| supino-reto | Supino reto com barra | livre | banco fixo; barra em [maoE, maoD] |
| levantamento-terra | Levantamento terra | pes | barra em [maoE, maoD] |
| desenvolvimento-halteres | Desenvolvimento com halteres (em pé) | pes | halter em [maoE] e halter em [maoD] |
| remada-curvada | Remada curvada com barra | pes | barra em [maoE, maoD] |
| rosca-direta | Rosca direta com barra | pes | barra em [maoE, maoD] |
| barra-fixa | Barra fixa (pegada pronada) | maos, posicaoAncora (0, 2.25, 0) | barraFixa fixa em (0, 2.25, 0) |
| elevacao-lateral | Elevação lateral com halteres | pes | halter em [maoE] e halter em [maoD] |

## O que cada animação TEM de mostrar (vai ser conferido numericamente)

Posição "embaixo"/"em cima" = o quadro do meio da repetição e os das pontas.
Use 3 a 5 quadros. Repetição de 2,5 a 4 s, com a descida (fase excêntrica)
mais lenta que a subida.

- **agachamento-livre**: pés na largura dos ombros e levemente abertos
  (coxa rotação externa 10–25, abdução 10–20). Embaixo: coxa pelo menos
  paralela ao chão (quadril na altura do joelho ou abaixo); joelhos apontando
  na direção dos pés (sem joelho para dentro); calcanhares no chão o tempo
  todo; tronco inclinado no máximo ~45° da vertical; coluna neutra (coluna e
  peito com flexão entre −10 e 15); a barra passa sempre por cima do meio do
  pé (na vista de lado, a barra fica a até 8 cm do meio do pé). Mãos
  segurando a barra atrás do pescoço, um pouco mais abertas que os ombros.
- **supino-reto**: deitado de costas no banco (banco com tampo em y ≈ 0.45),
  pés apoiados no chão, cabeça, costas e glúteo no banco. Embaixo: a barra
  encosta no peito (linha do mamilo, um pouco abaixo dos ombros); antebraços
  na vertical (punho em cima do cotovelo); cotovelos a 45–75° do tronco (não
  a 90°). Em cima: braços estendidos com a barra acima dos ombros. Pegada um
  pouco mais aberta que os ombros.
- **levantamento-terra**: começa com a barra no chão (centro da barra a
  y ≈ 0.22, raio da anilha), encostada na canela, por cima do meio do pé.
  Coluna neutra o tempo todo (nada de costas arredondadas). Braços sempre
  estendidos (cotovelo 0–5). A barra sobe em linha reta vertical, perto do
  corpo. Em cima: em pé, quadril e joelhos estendidos, sem jogar o tronco
  para trás.
- **desenvolvimento-halteres**: embaixo, halteres na altura dos ombros,
  antebraços na vertical; em cima, braços quase estendidos acima da cabeça,
  halteres sobre os ombros. Tronco reto, sem arquear a lombar (coluna com
  extensão no máximo 10).
- **remada-curvada**: quadril para trás, joelhos levemente flexionados (15–30),
  tronco inclinado 30–50° acima da horizontal (coluna neutra). A barra começa
  com braços estendidos e sobe até a parte baixa do abdômen, cotovelos indo
  para trás, perto do corpo. O tronco NÃO se move durante a repetição.
- **rosca-direta**: em pé, cotovelos colados ao corpo e parados (ombro com
  flexão no máximo 15 durante todo o movimento), só o antebraço se move:
  cotovelo de ~5 até ~140. Sem balançar o tronco.
- **barra-fixa**: começa pendurado com braços quase estendidos (cotovelo
  5–15). Sobe até o queixo passar a barra (cabeça na altura da barra ou
  acima), cotovelos indo para baixo e para os lados. Pernas juntas e quietas
  (podem ficar levemente flexionadas). Pegada um pouco mais aberta que os
  ombros.
- **elevacao-lateral**: em pé, cotovelos levemente flexionados (10–20) e
  fixos. Sobe os braços pelos lados até a altura dos ombros (ombro abdução
  80–90, NÃO acima de 90). Tronco parado.

## Textos (pt-BR, corretos e objetivos)

Para cada exercício: `musculosPrimarios`, `musculosSecundarios`,
`equipamentos`, `nivel`, `execucao` (4 a 6 passos), `dicas` (3 a 5),
`errosComuns` (3 a 5), `respiracao` (1 frase). Escreva como um personal
trainer experiente, sem exageros nem promessas.

## Como trabalhar

Para CADA exercício:
1. Escreva o JSON.
2. Rode `ferramentas/previa.sh Dados/exercicios/<id>.json 8`.
3. ABRA o PNG com a ferramenta Read e olhe com atenção, nas duas vistas:
   está com a cara do exercício certo? Pés no chão? Barra no lugar certo?
   Alguma parte do corpo atravessando o banco ou o chão? Braço torto?
4. Ajuste os ângulos e repita até ficar correto e sem problemas no rodapé.

Não acrescente código novo em `Core/` nesta tarefa, a não ser para corrigir
um bug real (explique no relatório). `ferramentas/testar.sh` tem de continuar passando.

## Entrega

`tarefas/004-relatorio.md`: para cada exercício, o que conferiu na prévia e
o que ainda acha que não está perfeito.
