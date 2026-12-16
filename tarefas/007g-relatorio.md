# Relatório da tarefa 007g — ponto do quadril e remada corrigida

## O que fiz

1. **`quadril` segue o rig** (`ferramentas/avatar/medir_proporcoes.py`): o ponto
   passou a ser o meio das cabeças de `upperleg01.L/.R` + (0, h, 0), com h = altura
   da cabeça de `spine05` acima desse meio (mulher h=0,011; homem h=0,005). Os dois
   JSON foram regerados (`Dados/avatar/proporcoes-mulher.json`,
   `proporcoes-homem.json`): `coxaE/D` = [±meia-largura, −h, 0] e a `coluna` foi
   medida a partir do novo ponto. `animar.py` ficou como estava (`MODO_QUADRIL
   ="meio"`, adendo da 007f).
2. **Remada** (`Dados/exercicios/remada-curvada.json`): só os alvos — t=0.45
   `maoE.posicao` = [0.22, 0.92, 0.10] (antes [0.25, 0.82, 0.18]) e `maoE.cotovelo`
   = [0.5, -0.3, -0.8] nos 3 quadros.
3. **Bug de medição da conferencia** (`ferramentas/avatar/conferencia.py`): o
   contato da remada saía 0,35 FORA porque `posicionar()` põe a barra por
   `location` e o `matrix_world` só recalcula na próxima avaliação da depsgraph —
   a contato media a barra com a posição do QUADRO ANTERIOR do laço. acrescentei
   `bpy.context.view_layer.update()` depois de `posicionar` (laço e bloco do
   contato). Com isso o contato da remada passou a ser medido no quadro certo.
4. Pipeline completo: `quadros.sh` (90 quadros), `animar.py`,
   `renderizar_animacao.py` e `conferencia.py` dos 8 exercícios nos 2 sexos.
   Olhei as prévias da remada, do supino e da barra fixa (nos 2 sexos).
5. Diagnosei o contato com `ferramentas/avatar/prova_remada.py` (novo, só
   diagnóstico): no quadro 41 a barra fica a 1,4 mm do eixo do tronco na malha —
   encosta na barriga, como a tarefa pede.

## Testes

`ferramentas/testar.sh`: **140 testes, 0 falhas** (Executed 140 tests, with
0 failures in 0.372 seconds).

## Conferência (90 quadros; limite de junta ≤ 0,015)

| par | juntas fora | pior junta | quadril | PES (fora) | BANCO | CONTATO |
|---|---|---|---|---|---|---|
| remada-curvada/mulher | 13/22 | coluna 0,0474 | **0,0039 OK** | 0/90 | — | **barra-tronco 0,0014 OK** |
| remada-curvada/homem | 13/22 | coluna 0,0600 | **0,0073 OK** | 0/90 | — | **barra-tronco 0,0025 OK** |
| supino-reto/mulher | 13/22 | coluna 0,0503 | 0,0060 OK | — | afunda 0,0573 FORA | barra-peito 0,0017 OK |
| supino-reto/homem | 13/22 | coluna 0,0633 | 0,0103 OK | — | afunda 0,0667 FORA | barra-peito 0,0013 OK |
| levantamento-terra/mulher | 13/22 | coluna 0,0483 | 0,0074 OK | 0/90 | — | anilha −0,0151 FORA |
| levantamento-terra/homem | 13/22 | topoCabeca 0,1449 | 0,0103 OK | 0/90 | — | anilha −0,0470 FORA |
| agachamento-livre/mulher | 7/22 | coluna 0,0478 | 0,0057 OK | 14/90 FORA | — | — |
| agachamento-livre/homem | 8/22 | topoCabeca 0,1449 | 0,0096 OK | 28/90 FORA | — | — |
| rosca-direta/mulher | 7/22 | coluna 0,0469 | 0,0069 OK | 0/90 | — | — |
| rosca-direta/homem | 11/22 | topoCabeca 0,1459 | 0,0107 OK | 0/90 | — | — |
| desenvolvimento-halteres/mulher | 9/22 | coluna 0,0469 | 0,0069 OK | 0/90 | — | — |
| desenvolvimento-halteres/homem | 12/22 | topoCabeca 0,1422 | 0,0107 OK | 0/90 | — | — |
| elevacao-lateral/mulher | 7/22 | coluna 0,0469 | 0,0069 OK | 0/90 | — | — |
| elevacao-lateral/homem | 9/22 | topoCabeca 0,1459 | 0,0107 OK | 0/90 | — | — |
| barra-fixa/mulher | 12/22 | coluna 0,0503 | 0,0060 OK | — (ancora maos) | — | — |
| barra-fixa/homem | 13/22 | topoCabeca 0,1418 | 0,0103 OK | — (ancora maos) | — | — |

## Comparação com a 007f (ela tinha 105 quadros)

- **Quadril: resolvido.** Em todos os pares ia de 0,036 a 0,046 FORA; agora vai
  de 0,0039 (remada/mulher) a 0,0107 (rosca/desenvolvimento/elevacao — homens),
  OK em todos os 16. Era o conflito de ~3,9 cm que o relatório da 007f apontou.
- **Contato da remada: resolvido.** 0,3556/0,3723 FORA → 0,0014/0,0025 OK. Duas
  causas: o alvo novo (barra na barriga, cotovelo além das costas — visível na
  prévia de lado) e o bug da matriz velha na conferência (item 3 acima).
- **Contato do supino:** continua OK (0,0017/0,0013, limite 0,04).
- **Anilha do terra:** mulher piorou um pouco (−0,0063 OK → −0,0151 FORA, 5 mm
  abaixo do limite de −0,01); homem continua FORA (−0,0411 → −0,0470). A anilha
  sai da altura das mãos, que mudam um pouco com a nova rotação da bacia
  (o vetor `coluna−quadril` mudou de direção).
- **Banco do supino:** afunda 0,057/0,067 (pedido ≤ 0,02) — igual à 007f
  (0,0585/0,0659), não piorou; é pré-existente.
- **Pé do agachamento:** 14/28 quadros fora de ±0,005 (na 007f eram 17/33 de
  105) — pré-existente, mesma ordem.
- **Juntas fora:** contagem parecida ou melhor que a 007f, menos a remada/mulher
  (8/22 → 13/22): o alvo novo mais alto (z=0,92) estica o braço do rig além do
  limite de junta — na mulher até 0,031 (punho/maoE) e no homem até 0,054
  (maoE). O critério da tarefa para a remada é o contato (barra ≤ 0,08), que
  passa com folga.

## O que ficou fora e por quê

- **Coluna FORA em todos os pares — estrutural, igual à 007f** (medido: 0,0469 a
  0,0503 na mulher; 0,0597 a 0,0633 no homem). O Core mede a `coluna` na cauda do
  `spine04` (trecho de 13 cm acima do quadril), mas a conferência compara com a
  cauda do `spine05`, que tem só ~8,2 cm: a cauda do `spine05` não alcança o ponto
  do Core e o erro sobe a cadeia (peito/pescoco 0,027–0,030, topoCabeca 0,034–0,038
  na mulher; 0,140–0,146 no homem). Não mexi nisso porque a tarefa mandou só o
  quadril e "não refatore
  o que já funciona". Se a auditoria quiser, mudar `TRONCO["coluna"]` de
  `("spine04", True)` para `("spine05", True)` em `medir_proporcoes.py` alinha a
  cadeia do tronco com o rig — mas isso muda os dois JSON e as animações todas.
- **Anilha do terra** e **banco do supino** fora, como acima (pré-existentes,
  excepto os 5 mm da mulher).

## Arquivos alterados/criados

- `ferramentas/avatar/medir_proporcoes.py` (quadril novo + docstring)
- `Dados/avatar/proporcoes-mulher.json`, `proporcoes-homem.json` (regerados)
- `Dados/exercicios/remada-curvada.json` (só os alvos)
- `ferramentas/avatar/conferencia.py` (update da view layer após `posicionar`)
- `ferramentas/avatar/prova_remada.py` (novo, diagnóstico do contato)

## Dúvidas

1. A `coluna` do Core deve continuar na cauda do `spine04` (como está) ou ir para
   o `spine05`? Só a segunda casa a conferência do tronco com o rig; não decidei
   por conta da regra de não refatorar.
2. O alvo da remada calibrado pela auditoria ([0.22, 0.92, 0.10]) fica ~3 cm fora
   do alcance confortável do rig (juntas 0,020–0,054 conforme o sexo). O contato
   passa; se o limite de junta valer também para a remada, o alvo precisa de
   outra calibragem.