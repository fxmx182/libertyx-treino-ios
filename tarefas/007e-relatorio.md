# Tarefa 007e — transferir o movimento (relatório)

## Parte A — Core: copiar o movimento aprovado nos corpos não padrão

`Animacao.posicoes(em:esqueleto:)` passou a dividir o caminho dos braços com
alvo:

- corpo **padrão**: IK como hoje (nada muda);
- corpo **não padrão**: calcula as posições do padrão (com IK) e, para cada braço
  com alvo, toma as três direções unitárias (ombro→cotovelo, cotovelo→punho,
  punho→mão) e as refaz no corpo com os comprimentos dele. Os ângulos do braço
  ficam iguais aos do movimento aprovado; a mão não fica mais no alvo do arquivo.

### Arquivos alterados/criados

- `Core/Sources/TreinoCore/Avatar/AnimacaoPose.swift` — novo `copiandoBracos` e
  `alvosDoInstante`; `resolverAlvos` agora recebe os alvos prontos e o esqueleto.
- `Core/Tests/TreinoCoreTests/AnimacaoCorpoTests.swift` — NOVO, 2 testes:
  - `testAnguloDoCotoveloIgualAoDoPadrao`: corpo com tronco 5 cm mais curto
    (coluna 0,12 → 0,07); ângulo ombro-cotovelo-punho igual ao do padrão em 4
    instantes, lados E e D, tolerância ±0,5°;
  - `testPadraoNadaMuda`: padrão dá posições idênticas com e sem argumento e a
    mão cai no alvo interpolado (1e-6).

Os 136 testes antigos passaram sem nenhuma alteração.

## Parte B — Blender: tronco 0,49 m (±0,015) nos dois corpos

Medida nova em `medidas_humanos.py`: `tronco` = cabeça de `root` até a média das
cabeças de `upperarm01.L/.R`, alvo 0,49 m, tolerância própria (`tolera`: 0,015 m
para o tronco, 0,001 m para as outras). `mede_tudo` agora aceita vários ossos de
chegada. `buscar_pesos.py` passou a usar `tolera` e `RODADAS` de 5 → 12 (a busca
oscila: mexer num alvo muda a escala e as outras medidas).

Pesos achados por bisseção (ambos `COMPLETO=True`; o tronco do homem já estava
dentro da tolerância com peso 0):

| medida            | mulher               | homem                |
|-------------------|----------------------|----------------------|
| coxa-joelho       | incr 0,276           | decr 0,125           |
| joelho-tornozelo  | incr 0,033           | decr 0,779           |
| ombro-cotovelo    | incr 0,640           | incr 0,438           |
| cotovelo-punho    | incr 0,584           | decr 0,300           |
| tronco            | incr 0,201           | incr 0,0             |

Corpos regenerados (`.cache-avatar/humano-mulher.blend`,
`humano-homem.blend`), prévias renderizadas e **olhadas**
(`previas/avatar/humano-mulher.png`, `humano-homem.png`): corpos em pé, pés no
chão, proporções aparentam normais.

Medidas dos blends gerados (`medir_proporcoes.py` →
`Dados/avatar/proporcoes-{mulher,homem}.json`):

- mulher: coxa-joelho 0,4200, joelho-tornozelo 0,3995, ombro-cotovelo 0,2896,
  cotovelo-punho 0,2596, tronco 0,4853 (alvo 0,49, dentro de ±0,015);
- homem: coxa-joelho 0,4200, joelho-tornozelo 0,4006, ombro-cotovelo 0,2900,
  cotovelo-punho 0,2604, tronco 0,4884 (dentro de ±0,015).

### Arquivos alterados

- `ferramentas/avatar/medidas_humanos.py` — medida `tronco`, `TOLERANCIA_TRONCO`
  e `tolera`, `mede_tudo` com média dos ossos de chegada.
- `ferramentas/avatar/buscar_pesos.py` — usa `tolera`, `RODADAS` 12.
- `ferramentas/avatar/gerar_humanos.py` — PESOS com o tronco (tabela acima).
- `Dados/avatar/proporcoes-mulher.json`, `proporcoes-homem.json` — regenerados.

## Testes

`ferramentas/testar.sh` (roda os dois corpos novos nos testes de proporções):

```
Executed 138 tests, with 0 failures (0 unexpected) in 0.335 (0.335) seconds
Test run with 0 tests in 0 suites passed after 0.001 seconds.
```

Tudo passa, incluindo `ProporcoesTests` (medidas ±0,001 nos dois JSON) e os dois
novos `AnimacaoCorpoTests`.

## Dúvidas / o que ficou faltando

- No corpo não padrão a mão **não** fica no alvo do arquivo (o movimento é copiado
  por ângulo). É o que a tarefa pede, mas significa que um alvo "errado" no JSON
  não se corrige mais nesses corpos.
- A busca de pesos ainda depende de rodadas repetidas para convergir; se alguém
  mexer nos alvos de medida, vale rodar `buscar_pesos.py` de novo.