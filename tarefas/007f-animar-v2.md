# Tarefa 007f — Animação dos humanos, versão 2

Agora o Core tem as medidas de cada corpo (007c–007e). Refaça a animação da
007b usando os quadros DO CORPO: `ferramentas/quadros.sh Dados/exercicios/<id>.json <N> <sexo>`
→ `.cache-avatar/quadros/<id>-<sexo>.json`. Com as medidas iguais, mirar os
ossos dá posição EXATA — não precisa mais de IK nem de deslocar o `root`.

## Mudanças em `animar.py` / `anim_rig.py`

1. **Mirar pelo vetor junta→junta**, não pela cauda do osso. Para cada osso,
   gire em volta da cabeça dele para que o vetor de A até B no humano fique
   paralelo ao vetor do Core (mesma tabela da 007c):
   | osso girado | vetor no humano (A → B) | vetor no Core |
   |---|---|---|
   | `spine05` | cabeça `root` → cauda `spine04` | quadril → coluna |
   | `spine03` | cauda `spine04` → cauda `spine02` | coluna → peito |
   | `spine01` | cauda `spine02` → cabeça `neck01` | peito → pescoco |
   | `neck01` | cabeça `neck01` → cabeça `head` | pescoco → cabeca |
   | `head` | cabeça `head` → topo da cabeça (medido na 007c) | cabeca → topoCabeca |
   | `upperarm01.X` | cabeça `upperarm01` → cabeça `lowerarm01` | ombro → cotovelo |
   | `lowerarm01.X` | cabeça `lowerarm01` → cabeça `wrist` | cotovelo → punho |
   | `wrist.X` | cabeça `wrist` → cabeça `finger3-1` | punho → mao |
   | `upperleg01.X` | cabeça `upperleg01` → cabeça `lowerleg01` | coxa → joelho |
   | `lowerleg01.X` | cabeça `lowerleg01` → cabeça `foot` | joelho → tornozelo |
   | `foot.X` | cabeça `foot` → ponta do sapato | tornozelo → pontaPe |
   Rotação mínima (`rotation_difference`), na ordem pai → filho, com
   `view_layer.update()` entre um e outro. Depois de `spine01`, gire-o no
   próprio eixo para a linha dos ombros bater com `ombroE − ombroD`.
2. Tire o IK e o `BANCO_SUBE`. A conferência tem de mostrar cada junta a
   **≤ 1,5 cm** do Core (se não der, investigue antes de seguir).
3. **Mãos fechadas na pegada**: se o exercício tem objeto preso nas mãos
   (`barra`, `halter`, `puxador`, `kettlebell`) ou é `barraFixa`, dobre os dedos:
   `finger2..5-1` 55°, `-2` 80°, `-3` 50°, e o polegar `finger1-2/-3` 35°
   (flexão = para dentro da palma; confira o sinal na imagem). Gire o antebraço
   (`lowerarm01`, no próprio eixo) para a linha dos nós dos dedos
   (`finger5-1` → `finger2-1`) ficar paralela à barra (`maoE − maoD`); no
   halter, paralela ao eixo do halter (componente de X do mundo perpendicular
   ao antebraço, como no app).
4. **Chão**: nos exercícios com âncora `pes`, desça/suba o `root` por uma
   constante do exercício para o z mínimo da sola (`shoes02`) em todos os
   quadros ser 0,000 (±0,005).
5. **Banco (supino)**: confira os DOIS lados: costas não afundam (> 2 cm) E não
   flutuam — o z mínimo dos vértices do tronco e o dos glúteos (até 0,20 m do
   `quadril`) ficam a no máximo 2 cm acima do tampo. Se o Core deixar o corpo
   flutuando, NÃO desloque: anote o valor no relatório (a auditoria ajusta o
   exercício).

## `renderizar_animacao.py`

- Câmera ortográfica que enquadra o corpo E os objetos em TODOS os quadros
  (margem de 10%) — nada cortado.
- Na vista de lado, anilhas e halteres em arame (`display_type = 'WIRE'`) para
  não tapar o corpo.

Faça `agachamento-livre`, `supino-reto` e `barra-fixa` (mulher) primeiro e olhe;
depois os 8 nos dois sexos. Arquivos ≤ ~200 linhas. Não mexa em `App/` nem `Core/`.
Entrega: `tarefas/007f-relatorio.md` com as tabelas de conferência.

## Adendo (auditoria, depois da 007e4)

- O `root` do rig NÃO fica no ponto `quadril` (que agora é o meio das articulações
  do quadril + 0,05). Posicione a cabeça do `root` em
  `quadril_core + R_bacia · (cabeça_root − quadril_humano)`, medidos em repouso.
- Os braços do Core agora copiam as direções do movimento aprovado (007e4), então
  com mirar exato a mão fica onde o Core diz; barra e halter vão presos nas mãos.
- Contatos medidos na MALHA (imprima na tabela):
  - supino: no quadro mais baixo, distância da barra (eixo) até a superfície do
    peito (vértices do corpo/camiseta) ≤ 0,04 m;
  - remada: no quadro mais alto, distância da barra até a superfície da barriga
    ≤ 0,08 m;
  - terra: no quadro mais baixo, anilhas tocando o chão (z mínimo do disco
    entre −0,01 e 0,02).
  Se algum falhar, NÃO force; anote o valor (a auditoria ajusta o exercício).
