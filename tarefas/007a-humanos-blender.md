# Tarefa 007a — Avatar humano: gerar os dois corpos no Blender

O usuário quer um avatar **bem humano** (não o manequim de cápsulas). Vamos usar
corpos do MakeHuman (licença CC0, pode ir no app) gerados no Blender pelo
complemento MPFB. Esta tarefa faz só os CORPOS; animar vem na 007b, o app na 007c.

## Ferramentas (já instaladas — não baixe nada)

- `ferramentas/blender.sh ferramentas/avatar/SCRIPT.py arg1 arg2` roda o Blender
  4.2 sem janela. No script, os argumentos são `sys.argv[sys.argv.index("--")+1:]`.
  Chame EXATAMENTE assim, da raiz, sem `cd`, sem pipes.
- Biblioteca de recursos (só ler): pasta `D` abaixo, com `clothes/`, `skins/`,
  `hair/`, `eyes/`, `eyebrows/`; cada item em `D/<tipo>/<nome>/<nome>.mhclo`
  (pele: `.mhmat`).
  `D = externos/home/.config/blender/4.2/extensions/.user/user_default/mpfb/data`
  (use o caminho absoluto a partir da raiz do projeto).

## API do MPFB que funciona (testada pela auditoria)

```python
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
from bl_ext.user_default.mpfb.services.targetservice import TargetService as T
bpy.ops.wm.read_factory_settings(use_empty=True)
macro = T.get_default_macro_info_dict()
macro["gender"] = 0.0  # 0 mulher, 1 homem
macro["muscle"] = 0.72; macro["weight"] = 0.55
corpo = H.create_human(macro_detail_dict=macro)     # malha do corpo
rig = H.add_builtin_rig(corpo, "default")            # esqueleto (armature)
H.set_character_skin(D + "/skins/young_caucasian_female/young_caucasian_female.mhmat",
                     corpo, skin_type="GAMEENGINE")  # textura simples (exportável)
H.add_mhclo_asset(D + "/eyes/high-poly/high-poly.mhclo", corpo, asset_type="Eyes")
H.add_mhclo_asset(D + "/eyebrows/eyebrow001/eyebrow001.mhclo", corpo, asset_type="Eyebrows")
H.add_mhclo_asset(D + "/hair/ponytail01/ponytail01.mhclo", corpo, asset_type="Hair")
H.add_mhclo_asset(D + "/clothes/shoes02/shoes02.mhclo", corpo, asset_type="Clothes")
```
Ossos do rig `default`: `root`, `spine05`…`spine01`, `neck01`, `head`,
`clavicle.L`, `shoulder01.L`, `upperarm01.L`, `upperarm02.L`, `lowerarm01.L`,
`lowerarm02.L`, `wrist.L`, `pelvis.L`, `upperleg01.L`, `upperleg02.L`,
`lowerleg01.L`, `lowerleg02.L`, `foot.L`, `toe1-1.L`… (e os `.R`). Confira os
nomes no próprio rig (imprima a lista) antes de usar.

## O que fazer

1. `ferramentas/avatar/gerar_humanos.py` com argumento `mulher` ou `homem`:
   - **mulher**: gender 0, pele `young_caucasian_female`, cabelo `ponytail01`,
     roupa `female_sportsuit01` (top + legging) e `shoes02`.
   - **homem**: gender 1, pele `young_caucasian_male`, cabelo `short02`,
     `shoes02`, **camiseta** = só a parte de cima de `male_casualsuit06`
     (sem a calça jeans) e **legging** = só a parte de baixo de
     `female_sportsuit01` (sem o top). Para separar: depois de carregar a roupa,
     no modo de edição use `bpy.ops.mesh.separate(type='LOOSE')`; das partes,
     fique com a de centro mais ALTO (camiseta) ou mais BAIXO (legging) e apague
     as outras. Se não separar em partes soltas, apague os vértices pela altura
     (abaixo/acima da cintura, osso `spine05`) e explique no relatório.
   - Altura: escale o OBJETO do rig (o corpo e roupas vêm junto) para que o
     topo da cabeça fique a **1,75 m** do chão — é a altura do esqueleto do Core.
   - Pés no chão (z = 0), olhando para −Y (frente), em pé (pose de descanso).
   - Salve `.cache-avatar/humano-<sexo>.blend`.
2. `ferramentas/avatar/renderizar_parado.py <sexo>`: abre o `.blend` e gera
   `previas/avatar/humano-<sexo>.png` (900×900) de frente e de lado lado a lado,
   motor `BLENDER_WORKBENCH` com `shading.color_type = 'TEXTURE'` (rápido), fundo
   cinza claro, câmera enquadrando o corpo inteiro.
3. Gere os dois `.blend` e os dois PNG, e OLHE os PNG (Read na imagem). Confira:
   roupa certa, nada da calça jeans no homem, sem top no homem, cabelo, pés no
   chão, altura 1,75 (imprima o z do topo da cabeça).
4. Imprima no relatório: lista dos ossos do rig, o z da cabeça, o z mínimo dos
   pés, o número de vértices de cada malha.

Arquivos ≤ ~200 linhas (CLAUDE.md, regra 7). Não mexa em `App/` nem em `Core/`.
`ferramentas/testar.sh` continua tendo de passar.
Entrega: `tarefas/007a-relatorio.md`.
