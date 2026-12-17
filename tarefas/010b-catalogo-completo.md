# Tarefa 010b — Catálogo completo de exercícios

**Antes, uma correção da 010** (auditoria): `mudarTotalDeSeries` só encerra
durante o descanso. Com 2 séries feitas, em `.emSerie`, mudar o total para 2
também tem de ir para `.realizado` (`fim = agora`). Corrija e ponha um teste.

O app precisa ter "todos os exercícios" de academia. Hoje há 8 em
`Dados/exercicios/`. Chegue a **pelo menos 110**, um JSON por exercício, no
MESMO formato dos atuais, mas **sem `animacao`** e com os campos da 010:
`seriesPadrao`, `repeticoes` e (quando for por tempo) `"tipo": "tempo"`.
Os 8 atuais ficam; acrescente neles `seriesPadrao` e `repeticoes` (e pode
tirar a `animacao` deles também: o avatar saiu do app).

## O que cobrir (mínimos)
| grupo | mín. | exemplos |
|---|---|---|
| peito | 12 | supino inclinado/declinado (barra, halter, máquina), crucifixo (halter, máquina/peck deck), crossover na polia (alta/baixa), flexão (normal, inclinada, declinada), paralelas para peito, pullover |
| costas | 12 | puxada frontal (aberta, fechada, supinada), remada baixa, remada unilateral com halter, remada cavalinho (T), remada na máquina, pulldown com braço reto, barra fixa (pronada/supinada), levantamento terra |
| ombros | 10 | desenvolvimento (barra, halter, máquina, Arnold), elevação lateral (halter, polia), elevação frontal, crucifixo inverso / voador inverso, face pull, remada alta |
| trapézio | 3 | encolhimento (barra, halter, máquina) |
| bíceps | 9 | rosca direta, alternada, martelo, concentrada, Scott, na polia, inclinada, 21, rosca inversa |
| tríceps | 9 | tríceps na polia (barra, corda), testa, francês, coice, mergulho no banco, paralelas, supino fechado, tríceps unilateral |
| antebraço | 3 | rosca de punho, rosca de punho invertida, farmer walk |
| quadríceps | 10 | agachamento (livre, frontal, sumô, búlgaro, goblet, hack), leg press 45°, cadeira extensora, afundo/passada, avanço caminhando, agachamento no Smith |
| posteriores | 6 | mesa flexora, cadeira flexora, stiff, terra romeno, good morning, flexora em pé |
| glúteos | 7 | elevação pélvica (hip thrust), ponte de glúteo, abdução na máquina, coice na polia, glúteo 4 apoios, step-up, terra sumô |
| adutores/abdutores | 3 | cadeira adutora, cadeira abdutora, abdução com elástico |
| panturrilhas | 4 | em pé (máquina), sentado, no leg press, unilateral com halter |
| abdômen/oblíquos | 10 | abdominal supra, infra, crunch na polia, prancha (tempo), prancha lateral (tempo), elevação de pernas na barra, russian twist, abdominal bicicleta, roda abdominal, dead bug |
| lombar | 3 | hiperextensão lombar, superman, bird dog |
| corpo inteiro/cardio | 5 | burpee, kettlebell swing, polichinelo, mountain climber (tempo), corda naval (tempo) |

## Regras de conteúdo
- `id` em kebab-case sem acento, único, = nome do arquivo. `nome` em pt-BR
  como se fala na academia brasileira (ex.: "Puxada frontal aberta",
  "Rosca Scott", "Cadeira extensora").
- `execucao`: 3 a 5 passos curtos e CORRETOS. `dicas`: 2 a 3.
  `errosComuns`: 2 a 3. `respiracao`: uma frase.
- `musculosPrimarios` / `musculosSecundarios` / `equipamentos` / `nivel` só
  com os valores que já existem nos enums do Core.
- `seriesPadrao`: 3 ou 4. `repeticoes`: faixa realista ("8–12", "10–15",
  "12–20" para panturrilha/abdômen, "30–60 s" para prancha).
- Se em dúvida sobre a técnica de um exercício, prefira não incluir a
  inventar.

## Teste
`Core/Tests/TreinoCoreTests/CatalogoCompletoTests.swift` que carrega
`../Dados/exercicios` e confere: ≥ 110 exercícios; ids únicos e iguais ao
nome do arquivo; todos os campos de texto não vazios e nas faixas acima;
mínimos por grupo (pelo primário) da tabela; todo equipamento do enum
aparece em pelo menos 1 exercício; nenhum `nome` repetido.

Escreva os JSON em lotes (um Write por arquivo). Rode o teste de vez em
quando (`ferramentas/testar.sh --filter CatalogoCompletoTests`).
`ferramentas/testar.sh` passando no fim. Entrega: `tarefas/010b-relatorio.md`
com a lista de exercícios por grupo.
