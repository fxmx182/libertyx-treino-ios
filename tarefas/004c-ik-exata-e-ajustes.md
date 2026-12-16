# Tarefa 004c — Braço por geometria exata, loop corrigido e ajuste final

Auditoria da 004b: aprovados `remada-curvada`, `rosca-direta`,
`elevacao-lateral` (e a dobradiça ficou boa). Sobraram dois bugs no Core, e
são eles que impedem os outros exercícios de ficarem certos.

## Bug 1 — o loop quebrou (regressão)

Com quadros em t=0 (joelho 0) e t=0.5 (joelho 100), duração 2 s, em
`tempo = 1.5` (f = 0.75) a pose tem de estar no meio do caminho de VOLTA
ao primeiro quadro (joelho 50). Hoje dá 100: depois do último quadro a pose
fica parada. A regra da 003 continua valendo: **o último quadro interpola de
volta para o primeiro**, no trecho de `t_último` até 1. O mesmo vale para
os alvos. Escreva um teste exatamente com esses números.

## Bug 2 — o braço não chega ao alvo

Casos que falham hoje:
- âncora `.pes`, alvo `maoE` no mundo `[0.25, 1.30, 0.35]` (alcançável): a
  mão fica a 15 cm do alvo em alguns tempos;
- `dobradica: 40` e alvo `maoE` no tronco `[0.42, 0.17, -0.08]`: a mão fica a
  8 cm do alvo;
- supino e desenvolvimento: o braço não estende (cotovelo para em ~118°
  quando o alvo pede o braço esticado).

Troque a busca numérica do `BracoIK` por uma solução **geométrica exata**
(o app e a prévia só usam posições, então não precisa achar ângulos):

```
S = posição do ombro, T = alvo (onde a MÃO fica)
L1 = 0.29 (ombro→cotovelo), L2 = 0.35 (cotovelo→mão = antebraço 0.26 + mão 0.09, punho reto)
dMin = distância com o cotovelo no limite de flexão (160°):
       sqrt(L1² + L2² − 2·L1·L2·cos(20°))
d = |T − S| limitado a [dMin, L1 + L2 − 0.0001]
u = (T − S) / |T − S|           (direção; se |T−S| ≈ 0 use a direção do polo)
a = (L1² − L2² + d²) / (2d)
h = sqrt(max(0, L1² − a²))
p = polo − (polo·u)u, normalizado (polo = direção do cotovelo no MUNDO,
    = rotação do peito aplicada a `cotovelo`; se p ≈ 0, use outro eixo)
cotovelo = S + u·a + p·h
mão      = S + u·d
punho    = cotovelo + (mão − cotovelo) · (0.26 / 0.35)
```
Determinístico, sem iteração. Testes: mão a < 1 mm do alvo quando
alcançável; alvo longe → braço reto (|mão−ombro| = 0.64) apontando para ele;
alvo perto demais → |mão−ombro| = dMin; cotovelo do lado do polo; os 3
casos acima.

Na tabela do `validar()`, o limite de flexão do cotovelo passa a **0...160**.

## Ajustes nos exercícios (depois dos bugs)

- **barra-fixa**: subir a barra para 2,32 m não muda nada, porque com a
  âncora nas mãos o corpo sobe junto. O critério é RELATIVO À BARRA: no alto,
  o ponto `cabeca` tem de ficar na altura da barra ou acima. Volte a barra e a
  `posicaoAncora` para 2,25 e, com o novo limite de 160°, flexione bem o
  cotovelo no alto (e incline levemente o tronco para trás, `raizRotacao`
  flexão −10 a −15, como na barra fixa real). Embaixo, cotovelo 5–15.
- **supino-reto**: embaixo a mão tem de ficar ~0,08–0,12 m acima do ponto
  `peito` (barra encostando no peito), antebraço vertical (polo do cotovelo
  para baixo e para fora no tronco); em cima braços estendidos.
- **desenvolvimento-halteres**: embaixo antebraço vertical (alvo das mãos
  por fora e um pouco acima dos ombros, cotovelo para baixo), em cima braços
  estendidos.
- **levantamento-terra**: a barra (meio das mãos) tem de ir RETA de
  `[0, 0.22, z]` até `[0, ~0.80, z]` com o MESMO z o tempo todo, sobre o meio
  do pé (z ≈ 0.06); braços estendidos o tempo todo (alvo alcançável com o
  braço reto: ajuste dobradiça/joelhos para o ombro ficar a ~0,64 m da
  barra); em cima: joelhos 0–5 e dobradiça 0 (em pé, quadril estendido);
  calcanhares no chão o tempo todo.
- **agachamento-livre**: no fundo, coxa pelo menos paralela (o ponto `coxaE`
  na altura do `joelhoE` ou abaixo); barra sobre o meio do pé
  durante toda a descida (equilibre com a dobradiça: quanto mais o quadril
  vai para trás, mais o tronco inclina).
- Remova a depuração temporária (`DBG`) do `previa`.

Não mexa nos 3 exercícios aprovados, a não ser que o bug do loop os afete
(confira as prévias deles no fim). `ferramentas/testar.sh` tem de passar.

## Entrega

`tarefas/004c-relatorio.md`, descrevendo o que as prévias MOSTRAM.
