# Relatório da tarefa 021 — Exercícios em aparelhos modernos

## O que foi feito

Nenhum dos 19 exercícios já existia (confirmei antes de começar): a execução
anterior só deixou a tarefa escrita. Criei os 19 JSONs novos, no formato de
`crucifixo-maquina.json` / `esteira.json` / `remada-maquina.json`.

- 17 de força e 2 de cardio (`bicicleta-de-ar` e `esqui-ergometro`, com
  `"tipo": "tempo"` e repetições em segundos).
- O primeiro músculo primário de cada um é o indicado entre colchetes na tarefa,
  então o cartão no app sai certo.
- Smith contado como `maquina`; os dois cardio entraram em
  `GrupoDoApp.idsDeCorpoInteiro`, e o teste passou de 15 para 17 nos três
  lugares onde o número aparece.

## Arquivos criados

`Dados/exercicios/`: `crucifixo-em-pe-maquina`, `crucifixo-inverso-em-pe-maquina`,
`supino-declinado-maquina`, `supino-articulado`, `pullover-maquina`,
`remada-cavalinho-apoiada`, `extensao-lombar-maquina`, `rosca-bayesiana`,
`rosca-polia-alta`, `triceps-mergulho-maquina`, `agachamento-cinto`,
`hack-invertido`, `abducao-em-pe-maquina`, `pull-through-polia`,
`glute-ham-raise`, `elevacao-pelvica-smith`, `rotacao-tronco-maquina`,
`bicicleta-de-ar`, `esqui-ergometro`. Catálogo foi de 208 para 227 arquivos.

## Arquivos alterados

- `Core/Sources/TreinoCore/Catalogo/GrupoDoApp.swift` — os dois ids de cardio.
- `Core/Tests/TreinoCoreTests/GrupoDoAppTests.swift` — 15 → 17 (comentário,
  `idsDeCorpoInteiro.count` e a contagem do cartão).

Nenhum JSON existente foi alterado.

## Testes

`ferramentas/testar.sh` passou:

```
Test Suite 'All tests' passed at 2026-12-20 09:08:19.198
	 Executed 276 tests, with 0 failures (0 unexpected) in 1.594 (1.594) seconds
```

`ferramentas/acentuar.py` ficou com TROCAS: 0.

## Dúvidas e coisas que ficaram

1. **Passos da execução:** a tarefa pede 4–6, mas
   `CatalogoCompletoTests.testTextosPreenchidosDentroDosLimites` exige 3 a 5.
   Usei 4 em todos os 19, que serve aos dois. Se quiser 5–6 passos, o teste
   precisa ser ajustado antes.
2. **`acentuar.py --gravar` não foi usado:** o único acento que faltava no
   catálogo inteiro era "apoiam" → "apóiam" (em `esqui-ergometro.json`), e eu
   corrigi na mão. O `--gravar` reescreve todos os 208 JSONs com
   `json.dump`, o que mexeria nos arquivos que a tarefa manda não alterar, sem
   trocar nenhum texto. As palavras da lista "DESCONHECIDAS" são todas
   corretas em pt-BR, só não estão no dicionário antigo do script
   (lombar, halter, supino, ghd, bayesiana...).
3. **Nomes dos exercícios:** precisei fugir um pouco dos rótulos da tarefa para
   não repetir nomes já no catálogo (`testNomesNaoRepetem`): usei "Pull through
   na polia" (sem "(entre as pernas)") e "Rosca na polia alta com os dois
   braços" (a descrição da polia alta ficou no `execucao`/`dicas`).
4. **Sem animação:** nenhum dos 19 ganhou campo `animacao` (a tarefa não pede).
   O avatar continua sem essas máquinas — em especial hack invertido, GHD e
   multi-quadril, que não têm animação parecida nenhuma no catálogo.