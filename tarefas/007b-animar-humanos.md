# Tarefa 007b — Animar os humanos com os movimentos aprovados

Os 8 exercícios já têm movimento aprovado (o esqueleto do Core). Agora o corpo
humano da 007a tem de fazer EXATAMENTE esse movimento. O Core manda; o humano segue.

## Entrada

`ferramentas/quadros.sh Dados/exercicios/<id>.json <N>` grava
`.cache-avatar/quadros/<id>.json`: `quadros[i].t` (0…1), `quadros[i].pontos`
(nome → [x,y,z]) e `quadros[i].objetos`. Use N = round(duracao × 30), com a
`duracao` do JSON do exercício (30 quadros por segundo; o último quadro emenda no
primeiro, então não repita o t=1).

**Eixos**: o Core usa Y para cima, Z para a frente, X para a ESQUERDA do avatar.
O Blender usa Z para cima e o humano olha para −Y. Conversão:
`blender = (x, −z, y)`.

## `ferramentas/avatar/animar.py <id> <sexo>`

Abre `.cache-avatar/humano-<sexo>.blend`, cria a action `<id>` no rig e, para
cada quadro, faz (trabalhe em coordenadas do MUNDO; `rig.matrix_world @ pb.matrix`;
o rig está escalado, então converta de volta com `rig.matrix_world.inverted()`):

1. **Zera a pose** (todas as rotações identidade, `root` na posição de descanso).
2. **Bacia (`root`)**: posição = ponto `quadril`. Orientação: monte uma base com
   X = `coxaE − coxaD` e "para cima" = `coluna − quadril` (Gram-Schmidt), e a
   mesma base na pose de descanso do humano (cabeças de `upperleg01.L/.R` e
   cabeça de `spine05`/`spine03`). Gire o `root` pela diferença.
3. **Mirar cada osso** na direção do segmento do Core, do pai para o filho (só
   depois de o pai estar pronto; chame `bpy.context.view_layer.update()`):
   rotação mínima `(cauda−cabeça atual).rotation_difference(direção do Core)`,
   aplicada em volta da cabeça do osso.
   | osso | direção do Core |
   |---|---|
   | `spine05` | quadril → coluna |
   | `spine03` | coluna → peito |
   | `spine01` | peito → pescoco |
   | `neck01` | pescoco → cabeca |
   | `head` | cabeca → topoCabeca |
   | `upperarm01.X` | ombroX → cotoveloX |
   | `lowerarm01.X` | cotoveloX → punhoX |
   | `wrist.X` | punhoX → maoX |
   | `upperleg01.X` | coxaX → joelhoX |
   | `lowerleg01.X` | joelhoX → tornozeloX |
   | `foot.X` | tornozeloX → pontaPeX |
   (X = E → `.L`, D → `.R`.) Depois de mirar `spine01`, gire-o em volta do
   próprio eixo para a linha dos ombros (`ombroE − ombroD`) bater.
4. **Âncora** (campo `ancora` da animação no JSON do exercício): translade o
   `root` para que o ponto de apoio do humano coincida com o do Core:
   `pes` → média dos tornozelos (cabeça de `foot.L/.R`) = média de
   `tornozeloE/D`; `maos` → média das mãos; `livre` → nada.
5. **Contato exato**: nos membros da âncora (pernas se `pes`, braços se `maos`),
   corrija com IK de 2 ossos analítica (você já fez uma no Core, `BracoIK`) ou
   restrição IK do Blender + bake (`bpy.ops.nla.bake(..., visual_keying=True,
   clear_constraints=True, bake_types={'POSE'})`). O tornozelo/punho do humano
   tem de cair a ≤ 1 cm do ponto do Core, com o joelho/cotovelo do lado certo.
6. Grave keyframes (`rotation_quaternion` de todos os ossos mexidos, `location`
   do `root`) no quadro i+1. Ao final salve `.cache-avatar/anim-<id>-<sexo>.blend`.

## Conferência (imprima uma tabela por exercício e sexo)

- maior distância de cada junta do humano até o ponto do Core (depois da âncora);
- `pes`: z mínimo dos vértices da MALHA deformada (`obj.evaluated_get(depsgraph)`)
  em cada quadro: tem de ficar entre −0,02 e 0,03 (pé no chão, sem afundar);
- supino: quantos vértices do corpo entram na caixa do banco (tampo em
  `posicao.y`, largura `tamanho.x`, comprimento `tamanho.z`); se o corpo afundar
  > 2 cm, ajuste com um deslocamento do `root` e registre no relatório.

## `ferramentas/avatar/renderizar_animacao.py <id> <sexo>`

PNG `previas/avatar/<id>-<sexo>.png`: 6 quadros (t = 0, 1/6, …) em 2 linhas
(de lado e de frente), `BLENDER_WORKBENCH` com textura, + objetos do exercício
(barra/halter presos ao meio das mãos do HUMANO; banco e barra fixa parados).

Faça `agachamento-livre` e `barra-fixa` primeiro, olhe os PNG; depois os 8, nos
dois sexos. Arquivos ≤ ~200 linhas. Não mexa em `App/` nem em `Core/`.
Entrega: `tarefas/007b-relatorio.md` com as tabelas de conferência.
