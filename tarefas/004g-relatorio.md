# Relatório da tarefa 004g — Dois números no agachamento

## O que fiz

Confira o estado antes de mexer: as `dobradica` do `agachamento-livre.json` ainda
estavam nos valores antigos (8 / 25 / 40 / 25 / 8), ou seja, nada da 004g tinha
sido feito. Apliquei exatamente o que a tarefa pede, só na `dobradica`:

| quadro t | antes | depois |
|---|---|---|
| 0    | 8  | 18 |
| 0.25 | 25 | 40 |
| 0.5  | 40 | 40 (sem mudança) |
| 0.8  | 25 | 40 |
| 1    | 8  | 18 |

Nada mais foi tocado: nem `articulacoes`, nem `alvos`, nem textos.

## Arquivos alterados

- `Dados/exercicios/agachamento-livre.json` — 4 valores de `dobradica` alterados.
- `previas/agachamento-livre.png` — prévia regenerada.

Nenhum arquivo novo, nenhuma mudança de código no `Core`.

## Prévia

`ferramentas/previa.sh Dados/exercicios/agachamento-livre.json` → `sem problemas`
e PNG em `previas/agachamento-livre.png`. Olhei os 8 quadros: o tronco desce mais
inclinado que antes (dobradica maior), os pés ficam no chão (ancora `pes`), e a
barra continua presa às duas mãos em todos os quadros. Nada de membros quebrados
ou flutuando.

Nota: rodei `previa.sh` sem argumento na primeira vez e ele saiu com
`$1: variável não associada` — o script exige o caminho do JSON. Corrigido na
seguida.

## Testes

`ferramentas/testar.sh`, da raiz do projeto:

```
Executed 116 tests, with 0 failures (0 unexpected) in 0.558 (0.558) seconds
Test Suite 'All tests' passed
```

Tudo passou. Em particular, `ArquivosExerciciosTests.testTodosOsArquivosValidam`
(cobre o agachamento no catálogo) e `CatalogoTests.testCarregarAgachamentoLivreReal`.

## Dúvidas

- A tarefa fala em "quadros t=0 e t=1" e "t=0.25 e t=0.8" — são os extremos e os
  intermediários da descida, não os 8 quadros da prévia. Interpretei como os
  `t` do JSON, que é o que o arquivo tem.
- Como a do fundo (t=0.5) já era 40, a descida agora vai 18 → 40 → 40 → 40 → 18:
  o tronco já começa bem inclinado na embaixada e só a perna abre até o fundo.
  Visualmente o começo parece um pouco "na frente" demais para uma embaixada de
  agachamento livre, mas foi o número pedido, então não mexi.