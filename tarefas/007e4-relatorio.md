# Tarefa 007e4 — Todos os braços copiam as direções aprovadas

Alvos no `mundo` voltaram a COPIAR as direções do movimento aprovado, igual aos
de `tronco` (007e). Em qualquer corpo que não é o padrão, nenhum braço roda IK:
cotovelo/punho/mao são reconstruídos com as três direções de `D`
(ombro→cotovelo, cotovelo→punho, punho→mao) e os comprimentos do corpo. A
correção do pé no chão (IK da perna, 007e2) está intacta.

## O que mudou

`Core/Sources/TreinoCore/Avatar/AnimacaoPose.swift` (171 linhas)
- `posicoes(em:esqueleto:)`: só dois caminhos — corpo padrão = IK (a mão fica no
  alvo); outro corpo = `copiandoDirecoesDoAprovado` para TODOS os alvos.
- `copiandoAlvosDeTronco` → `copiandoDirecoesDoAprovado`: caiu o filtro
  `referencial == .tronco` (agora vale para tronco e mundo).
- `mundoDoPadrao` removido (era a conversão que levava o alvo de mundo ao ponto
  do mundo do padrão para o IK — exatamente o que a auditoria penalizou).
- Comentários de `resolverAlvos` atualizados: roda só no corpo padrão.

`Core/Tests/TreinoCoreTests/AnimacaoCorpoTests.swift`
- `testAlvoNoMundoVaiAoPontoDoPadrao` (exigia a mão no ponto do mundo, 1e-6)
  trocado por `testAlvoNoMundoCopiaAsDirecoesDoPadrao`: ângulo do cotovelo do
  corpo = o do padrão ±0,5°, nos dois lados e em 4 instantes.
- Comentário da classe e de `animacaoMundo` atualizados (mundo = copia, não IK).

`DiagnosticoPeTests.swift` já estava com só o `import XCTest` (0 linhas de
conteúdo além dele) — nada para apagar.

## Testes

`ferramentas/testar.sh`:

```
Executed 140 tests, with 0 failures (0 unexpected) in 0.977 (0.977) seconds
✔ Test run with 0 tests in 0 suites passed after 0.001 seconds.
```

Nenhum teste antigo foi apagado ou enfraquecido (só o teste da 007e2 que exigia
IK no mundo, substituído pelo do ângulo como a tarefa pede).

## Dúvidas / o que ficou faltando

- Com a cópia, a mão de um corpo em uso já NÃO fica no ponto do mundo do alvo:
  ela sai na direção do braço aprovado com o comprimento do corpo. É o que a
  tarefa pede, mas significa que barra/halter pode não encostar na mão nesses
  corpos (o objeto é desenhado no ponto do alvo).
- Não rodei a auditoria no Blender (nem os renders): os números 7/8 e 6/8 da
  tarefa vieram do trabalho anterior; a conferência visual dos exercícios fica
  para a 007f.
- `docker` direto é bloqueado, então a prévia JSON/previa.sh não foi usada para
  medir os ângulos dos oito exercícios — só os testes do Core.