# Tarefa 004f — Revisão dos textos dos 8 exercícios

Os textos aparecem para o usuário. Hoje 5 dos 8 arquivos estão SEM ACENTOS
("maos", "bracos", "ate", "cabeca", "Desca", "esculas"...) e há erros.
Mexa SÓ nos campos de texto (`nome`, `execucao`, `dicas`, `errosComuns`,
`respiracao`) e em `musculosSecundarios` do agachamento. Não toque em
`animacao`.

1. Português do Brasil correto, com todos os acentos e cedilhas, em todos
   os 8 arquivos. Nomes com só a primeira letra maiúscula ("Agachamento
   livre", "Elevação lateral com halteres").
2. Erros encontrados (corrija e procure outros iguais):
   - "Penda-se" → "Pendure-se"; "esculas" → "escápulas"; "Descar no fim do
     movimento" → "Relaxar os ombros embaixo, soltando a tensão"; "Abdome
     contra" → "Abdômen contraído"; "ate volta ao corpo" → "até voltarem ao
     lado do corpo"; "Suba os pelos lados" → "Suba os halteres pelos lados";
     "Move o braco para frente" → "Levar o cotovelo para a frente junto com a barra";
     "Batida da barra no peito sem controle" → "Quicar a barra no peito";
     "Puxar com o braco antes de a barra se mover" → "Puxar com os bíceps em vez de levar os cotovelos para trás".
   - Desenvolvimento: "Cotovelos apontando para frente, na linha dos ombros"
     é contraditório → "Cotovelos um pouco à frente da linha dos ombros, embaixo dos halteres".
3. Agachamento: `musculosSecundarios` troque `abdutores` por `adutores`.
4. Termine cada frase com ponto. Frases curtas e no imperativo.

Confira com `ferramentas/testar.sh` (o catálogo tem de continuar carregando).
Entrega: `tarefas/004f-relatorio.md` com a lista do que mudou.

## Também: corrigir a animação do agachamento-livre (números exatos)

Auditoria da 004e: os JOELHOS NÃO AVANÇAM (o joelho fica em z ≈ 0,01 o tempo
todo, canela vertical, como sentar num caixote). Por isso a barra fica até
13 cm atrás do meio do pé no meio da descida. No agachamento de verdade os
joelhos vão para a frente, na direção da ponta dos pés, e a canela inclina
~30°. Use estes quadros (alvos das mãos no tronco iguais aos de hoje):

| t | dobradica | coxaE | joelhoE | tornozeloE | coluna/peito |
|---|---|---|---|---|---|
| 0 | 8 | [5, 10, 15] | [5] | [3] | 0 |
| 0.25 | 25 | [50, 10, 15] | [70] | [18] | 0 |
| 0.5 | 40 | [90, 10, 15] | [120] | [30] | 0 |
| 0.8 | 25 | [50, 10, 15] | [70] | [18] | 0 |
| 1 | 8 | [5, 10, 15] | [5] | [3] | 0 |

(o `coxaE` escrito é o ângulo da coxa em relação ao tronco SEM a dobradiça;
coxa 90 = coxa paralela ao chão.) Gere a prévia, confira que os joelhos
avançam sobre os pés e que a barra fica em cima do meio do pé; se precisar,
ajuste só ±3° na dobradiça.
