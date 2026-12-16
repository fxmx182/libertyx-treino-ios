# Relatório — Tarefa 002: Esqueleto do avatar (matemática)

## O que foi feito

A tarefa veio com parte do trabalho já existente de uma execução anterior:
os arquivos de `Core/Sources/TreinoCore/Avatar/` existiam, mas o `Esqueleto`
tinha bugs e os testes cobriam pouco. Esta execução:

1. **Verificou os arquivos existentes** (`Vetor3`, `Angulos`, `Ponto`, `Pose`)
   contra a tarefa — estavam corretos; nada alterado neles.
2. **Corrigiu o `Esqueleto.swift`**, que tinha três bugs:
   - **Ordem de composição da cinemática direta**: a rotação do próprio ponto
     agora é aplicada PRIMEIRO, depois a acumulada do pai (antes estava
     invertido).
   - **Sinais de abdução/rotacao**: abdução + = para fora nos membros (E em
     +X, D em −X) e para a esquerda no tronco; rotação espelhada no lado D.
     Adicionado `sinalDeLadoD` como extensão de `Ponto`.
   - **Graus vs radianos**: os ângulos de `Angulos` estão em graus e eram
     passados direto para `cos`/`sin`; agora converte para radianos.
3. **Renomeou** um teste com acento (`testRepousoBracosCaídos` →
   `testRepousoBracosCaidos`), pela regra 5 do CLAUDE.md.
4. **Completou os testes** exigidos pela seção 6 da tarefa, divididos em
   três arquivos (regra 7, ~200 linhas por arquivo):
   - `EsqueletoTests.swift` (existente): tabela do repouso (2), pés no chão,
     simetria E/D no repouso.
   - `EsqueletoSinaisTests.swift` (NOVO): um teste por frase da seção 4 —
     raiz (flexão ±90, abdução, rotação), coluna (3), ombro (flexão +90/+180/−90,
     abdução E/D, rotação externa), cotovelo, punho, coxa (flexão ±90, abdução,
     rotação externa), joelho, tornozelo. Inclui valores exatos esperados
     (ex.: ombro flexão 90 → cotoveloE.z = 0.29) com tolerância 0.001 m.
   - `EsqueletoInvarianciaTests.swift` (NOVO): comprimento dos segmentos
     invariante em 4 poses variadas, `posicoes` contém todos os pontos,
     `segmentos` = todos os pontos com pai, D espelha E com ângulos iguais,
     `Angulos` decodifica `[30]`/`[30,10]`/`[30,10,5]`, `Vetor3` decodifica
     `[1,2,3]`.

Sem dependências externas; só Foundation. `Core` não importa UIKit/SwiftUI/SceneKit.

## Arquivos criados/alterados

- Alterado: `Core/Sources/TreinoCore/Avatar/Esqueleto.swift` (3 correções de bugs)
- Alterado: `Core/Tests/TreinoCoreTests/EsqueletoTests.swift` (nome sem acento)
- Criado: `Core/Tests/TreinoCoreTests/EsqueletoSinaisTests.swift`
- Criado: `Core/Tests/TreinoCoreTests/EsqueletoInvarianciaTests.swift`

## Resultado dos testes

`ferramentas/testar.sh` (suíte completa, da raiz do projeto):

```
Test Suite 'All tests' passed at 2026-12-16 10:08:48.969
	 Executed 75 tests, with 0 failures (0 unexpected) in 0.419 (0.419) seconds
```

Todos os 75 testes passam: 11 AnilhasTests, 15 CronometroDescansoTests,
6 EsqueletoInvarianciaTests, 20 EsqueletoSinaisTests, 4 EsqueletoTests,
6 ModelosTests, 7 RecordesTests, 6 UmRMTests (tarefas 001 seguem passando).

## Dúvidas / o que ficou faltando

- Os bugs do `Esqueleto` da execução anterior (ordem de composição, sinais,
  graus/radianos) foram encontrados conferindo a especificação à mão; os
  testes novos da seção 4 são exatos (valores numéricos) justamente para
  travar essas convenções.
- A ordem R = R_flexao · R_abducao · R_rotacao da seção 3 foi implementada
  como `{ v in rx(rz(ry(v))) }` (rotação primeiro no vetor, depois abdução,
  depois flexão). Os testes da seção 4 confirmam as saídas esperadas, mas
  poses com múltiplos ângulos simultâneos (ex.: flexão + abdução juntos) não
  têm teste com valor exato — só a invariância de comprimento as cobre.
- Nada do `App/` foi tocado (compila só no CI do macOS), como manda a tarefa.