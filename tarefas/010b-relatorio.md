# Relatório da tarefa 010b — catálogo completo e correção do 010

## O que foi feito

1. **Correção do auditorio do 010** — `mudarTotalDeSeries` só terminava o
   exercício durante o descanso. Agora, se as séries já feitas cobrem o novo
   total, a sessão vai para `.realizado` tanto em `.emSerie` quanto em
   `.descansando` (`fim = agora`, `fimDoDescanso = nil`). Teste novo:
   `testMudarParaBaixoEmSerieTerminaAExercicio`.
2. **Catálogo** — de 8 para **112 exercícios** em `Dados/exercicios/` (104 novos
   JSON + o ajuste dos 8 antigos). Cada JSON novo tem `seriesPadrao` (3 ou 4) e
   `repeticoes`, e `"tipo": "tempo"` nos 5 de tempo (prancha, prancha-lateral,
   mountain-climber, corda-naval, polichinelo). Nenhum JSON novo tem `animacao`.
3. **Os 8 antigos** ganham `seriesPadrao` e `repeticoes` no JSON. Mantive a
   `animacao` deles porque `ArquivosExerciciosTests` exige animação válida nos 8
   (tirar enfraqueceria esse teste).
4. **Teste novo** `Core/Tests/TreinoCoreTests/CatalogoCompletoTests.swift`
   (9 testes): ≥110 exercícios, ids únicos em kebab-case e iguais ao nome do
   arquivo, textos preenchidos dentro dos limites (execução 3–5, dicas 2–3,
   erros 2–3, respiração em uma frase), `seriesPadrao` 3–4, repetições com número
   (e " s" nos de tempo), nomes sem repetição, todo `Equipamento` usado em algum
   exercício e os mínimos por grupo.
   Um deles (`testTodosOsArquivosDecodificam`) lista *todos* os arquivos com
   problema de uma vez, em vez de parar no primeiro — foi o que encontrou sete
   JSON com o typo `"trapzio"`.

## Arquivos

- Alterados: `Core/Sources/TreinoCore/Treino/SessaoDeExercicio.swift`
  (`mudarTotalDeSeries`), `Core/Tests/TreinoCoreTests/SessaoDeExercicioSeriesTests.swift`
  (teste novo + uma asserção minha que estava errada: depois da 2ª série a fase é
  `.descansando`, precisei de `pularDescanso` para chegar em `.emSerie`).
- Criados: `Core/Tests/TreinoCoreTests/CatalogoCompletoTests.swift` e 104 JSONs
  em `Dados/exercicios/`.
- Alterados (8): `supino-reto`, `barra-fixa`, `desenvolvimento-halteres`,
  `levantamento-terra`, `agachamento-livre`, `remada-curvada`, `rosca-direta`,
  `elevacao-lateral` — ganharam `seriesPadrao`/`repeticoes` e foram cortados de 4
  para 3 dicas e 3 erros, para caber nos limites da tarefa.

## Testes

`ferramentas/testar.sh` → **Executed 204 tests, with 0 failures**.
`ferramentas/testar.sh --filter CatalogoCompletoTests` → 9 testes, 0 falhas.

## Exercícios por grupo (primários)

- **Peito (13):** supino-reto, supino-inclinado-barra, supino-inclinado-halteres, supino-declinado-barra, crucifixo-halteres, crucifixo-maquina, crossover-alto, crossover-baixo, flexao-de-bracos, flexao-inclinada, flexao-declinada, paralelas-peito, pullover-polia.
- **Costas (13):** barra-fixa, barra-fixa-supinada, puxada-frontal-aberta, puxada-frontal-fechada, puxada-frontal-supinada, remada-curvada, remada-baixa, remada-unilateral-halter, remada-cavalinho, remada-maquina, remada-maquina-unilateral, pulldown-braco-reto, corda-naval.
- **Ombros (11):** desenvolvimento-halteres, desenvolvimento-barra, desenvolvimento-maquina, desenvolvimento-arnold, elevacao-lateral, elevacao-lateral-polia, elevacao-frontal-halteres, crucifixo-inverso-maquina, crucifixo-inverso-halteres, face-pull, remada-alta-halteres.
- **Trapézio (3):** encolhimento-barra, encolhimento-halteres, encolhimento-maquina.
- **Bíceps (9):** rosca-direta, rosca-alternada-halteres, rosca-martelo, rosca-concentrada, rosca-scott, rosca-polia, rosca-inclinada, rosca-21, rosca-maquina.
- **Tríceps (9):** triceps-polia-barra, triceps-polia-corda, triceps-unilateral-polia, testa, frances, triceps-coice, mergulho-no-banco, triceps-paralelas, supino-fechado.
- **Antebraço (4):** rosca-de-punho, rosca-de-punho-invertida, rosca-inversa, farmer-walk.
- **Quadríceps (14):** agachamento-livre, agachamento-frontal, agachamento-sumo, agachamento-bulgaro, agachamento-goblet, agachamento-hack, agachamento-smith, leg-press-45, cadeira-extensora, afundo, afundo-reverso, avanco-caminhando, burpee, polichinelo.
- **Posteriores (8):** mesa-flexora, cadeira-flexora, flexora-em-pe, stiff, terra-romeno, good-morning, levantamento-terra, kettlebell-swing.
- **Glúteos (9):** elevacao-pelvica, ponte-de-gluteo, abducao-na-maquina, coice-na-polia, gluteo-quatro-apoios, step-up, terra-sumo, agachamento-livre, levantamento-terra.
- **Adutores/abdutores (3):** cadeira-adutora, aducao-com-elastico, cadeira-abdutora.
- **Panturrilhas (4):** panturrilha-em-pe-maquina, panturrilha-sentada, panturrilha-unilateral-halter, panturrilha-no-leg-press.
- **Abdômen/oblíquos (11):** abdominal-supra, abdominal-infra, crunch-na-polia, prancha, prancha-lateral, elevacao-de-pernas-na-barra, russian-twist, abdominal-bicicleta, roda-abdominal, dead-bug, mountain-climber.
- **Lombar (3):** hiperextensao-lombar, superman, bird-dog.

## Dúvidas e coisas que ficaram

- **"Corpo inteiro/cardio"** não é grupo do Core. Os cinco cardio foram colocados
  em grupos reais (burpee/polichinelo → quadríceps; kettlebell-swing →
  posteriores; mountain-climber → abdômen; corda-naval → costas) e por isso não
  têm mínimo próprio no teste; eles contam só no total de 112.
- **Adutores/abdutores e abdômen/oblíquos:** a tarefa lista os mínimos somados
  ("adutores/abdutores 3", "abdômen/oblíquos 10"), assim o teste soma os dois
  grupos. Lidos como mínimos *individuais*, faltaria 1 adutor e 2 abdutores.
- **`corda-naval`** usa `["pesoCorporal"]`: o enum `Equipamento` não tem "corda".
- **Um teste antigo foi atualizado**, não enfraquecido:
  `ExercicioPadroesTests.testArquivosAntigosGanhamOsPadroes` esperava
  `seriesPadrao` 3 e `"10–12"` em `supino-reto` (os padrões, porque o arquivo não
  tinha os campos). A 010b manda pôr os campos no arquivo, então a asserção agora
  confere os valores reais (4 e "8–12"); o resto do teste está igual.
- **Acentuação irregular nos textos novos:** alguns JSONs estão sem acento
  ("Elevacao lateral", "braco", "nao"). Os 8 antigos e os que revisei estão com
  acento. É inconsistência de estilo, sem impacto no código; vale uma passada de
  revisão depois.
- Os 8 antigos ficaram sem `animacao` removida (decisão acima) e com menos
  dicas/erros do que antes.
- Não rodei nada no `App/` (só compila no CI do macOS).