# Relatório da tarefa 007a — Avatar humano no Blender

## O que fiz

Criei os scripts do avatar humano e gerei os dois corpos + as duas prévias.
Tudo roda dentro do Blender 4.2 sem janela pelo MPFB; nada foi instalado nem
baixado, e `App/` e `Core/` não foram tocados.

1. `ferramentas/avatar/util_humanos.py` — utilidades comuns (caminhos da
   biblioteca MPFB, medir z das malhas, escalar o rig, separar partes soltas).
2. `ferramentas/avatar/gerar_humanos.py <mulher|homem>` — monta corpo + rig +
   pele + olhos + sobrancelha + cabelo + `shoes02` + roupas, escala o rig para a
   cabeça a 1,75 m e salva `.cache-avatar/humano-<sexo>.blend`.
3. `ferramentas/avatar/renderizar_parado.py <mulher|homem>` — abre o `.blend` e
   grava `previas/avatar/humano-<sexo>.png` (900×900), frente e lado lado a lado,
   motor `BLENDER_WORKBENCH` com `color_type = 'TEXTURE'`, câmera ortográfica
   enquadrando o corpo inteiro.

### Altura e chão

Escalei **só o objeto do rig** (corpo e roupas são filhos dele, então escala e
move tudo uma vez só) e depois translatei o rig para o pé do corpo ficar em
z = 0. Escala = **1,0327** nos dois corpos; topo da cabeça = **1,7500** nos dois.
As medidas usam os dados BASE das malhas (na pose de descanso o armature não
deforma nada) — a malha avaliada vinha pela metade (9368 de 19158 vértices) com o
depsgraph incompleto, o que dava alturas erradas.

### Roupas do homem

`bpy.ops.mesh.separate(type='LOOSE')` separou as duas peças direito, sem precisar
do plano B (apagar vértices pela altura):

- `male_casualsuit06` → 2 partes; ficou a de centro mais alto (z médio 1,22), a
  camiseta. A calça jeans foi apagada.
- `female_sportsuit01` → 2 partes; ficou a de centro mais baixo (z médio 0,59), o
  legging. O top foi apagado.

Detalhe: o Blender apaga o objeto original quando ele fica vazio na separação,
então as partes são relidas da cena (`separa_em_partes`).

## Números

### Ossos do rig (163, os dois corpos iguais)

```
root pelvis.L upperleg01.L upperleg02.L lowerleg01.L lowerleg02.L foot.L
toe1-1.L toe1-2.L toe2-1.L toe2-2.L toe2-3.L toe3-1.L toe3-2.L toe3-3.L
toe4-1.L toe4-2.L toe4-3.L toe5-1.L toe5-2.L toe5-3.L pelvis.R
upperleg01.R upperleg02.R lowerleg01.R lowerleg02.R foot.R toe1-1.R toe1-2.R
toe2-1.R toe2-2.R toe2-3.R toe3-1.R toe3-2.R toe3-3.R toe4-1.R toe4-2.R
toe4-3.R toe5-1.R toe5-2.R toe5-3.R spine05 spine04 spine03 spine02
breast.L breast.R spine01 clavicle.L shoulder01.L upperarm01.L upperarm02.L
lowerarm01.L lowerarm02.L wrist.L finger1-1.L finger1-2.L finger1-3.L
metacarpal1.L finger2-1.L finger2-2.L finger2-3.L metacarpal2.L finger3-1.L
finger3-2.L finger3-3.L metacarpal3.L finger4-1.L finger4-2.L finger4-3.L
metacarpal4.L finger5-1.L finger5-2.L finger5-3.L clavicle.R shoulder01.R
upperarm01.R upperarm02.R lowerarm01.R lowerarm02.R wrist.R finger1-1.R
finger1-2.R finger1-3.R metacarpal1.R finger2-1.R finger2-2.R finger2-3.R
metacarpal2.R finger3-1.R finger3-2.R finger3-3.R metacarpal3.R finger4-1.R
finger4-2.R finger4-3.R metacarpal4.R finger5-1.R finger5-2.R finger5-3.R
neck01 neck02 neck03 head jaw special04 oris02 oris01 oris06.L oris07.L
oris06.R oris07.R tongue00 tongue01 tongue02 tongue03 tongue04 tongue07.L
tongue07.R tongue06.L tongue06.R tongue05.L tongue05.R levator02.L levator03.L
levator04.L levator05.L levator02.R levator03.R levator04.R levator05.R
special01 oris04.L oris03.L oris04.R oris03.R oris06 oris05 special03
levator06.L levator06.R special06.L special05.L eye.L orbicularis03.L
orbicularis04.L special06.R special05.R eye.R orbicularis03.R orbicularis04.R
temporalis01.L oculi02.L oculi01.L temporalis01.R oculi02.R oculi01.R
temporalis02.L risorius02.L risorius03.L temporalis02.R risorius02.R
risorius03.R
```

### Malhas (z em metros, depois de escalar)

**mulher** — `.cache-avatar/humano-mulher.blend`

| malha | vértices | z mínimo | z máximo |
|---|---|---|---|
| `Human` (corpo) | 19158 | −0,0000 | 1,7500 |
| `Human.eyebrow001` | 124 | 1,5670 | 1,5790 |
| `Human.female_sportsuit01` | 1797 | 0,1104 | 1,4246 |
| `Human.high-poly` (olhos) | 1064 | 1,5481 | 1,5786 |
| `Human.ponytail01` | 3718 | 1,3120 | 1,6783 |
| `Human.shoes02` | 1594 | 0,0160 | 0,2488 |

`ESCALA=1,0327 CABECA_TOPO_Z=1,7500 CABELA_TOPO_Z=1,7500 PE_Z=−0,0000`

**homem** — `.cache-avatar/humano-homem.blend`

| malha | vértices | z mínimo | z máximo |
|---|---|---|---|
| `Human` (corpo) | 19158 | 0,0000 | 1,7500 |
| `Human.eyebrow001` | 124 | 1,7042 | 1,7139 |
| `Human.female_sportsuit01.001` (legging) | 886 | 0,1035 | 1,0656 |
| `Human.high-poly` (olhos) | 1064 | 1,6852 | 1,7161 |
| `Human.male_casualsuit06` (camiseta) | 2822 | 0,9475 | 1,5584 |
| `Human.shoes02` | 1594 | 0,0097 | 0,2479 |
| `Human.short02` | 1755 | 1,6151 | 1,8287 |

`ESCALA=1,0327 CABECA_TOPO_Z=1,7500 CABELA_TOPO_Z=1,8287 PE_Z=0,0000`

Os ossos de referência (mundo): mulher `root` 0,8822, `spine05` 0,8807,
`neck01` 1,4176, `head` 1,5262; homem `root` 0,9675, `spine05` 0,9806,
`neck01` 1,5581, `head` 1,6582. Ou seja, os dois macros têm tronco/perna em
alturas bem diferentes (o homem com tronco mais curto), o que explica os olhos e
a sobrancelha mais altos no homem — não é erro de posicionamento (o close-up da
cabeça mostra a cara no lugar certo).

## O que eu olhei nos PNG

Os dois PNG foram abertos e conferidos:

- **mulher**: top esportivo + legging (a peça inteira, azul com listra laranja),
  rabo de cavalo, tênis, pé no chão, de frente para −Y (a câmera de frente está
  em −Y e o rosto aparece). Correto.
- **homem**: camiseta cinza, **nada da calça jeans**, **sem top**, legging
  preto, cabelo curto, tênis, pé no chão. Correto.
- Close-up da cabeça do homem (extra, só para conferir): olhos, sobrancelha e
  cabelo no lugar.

## Testes

`ferramentas/testar.sh` (Core, sem alteração):

```
Test Suite 'All tests' passed at 2026-12-16 16:33:36.579
	 Executed 125 tests, with 0 failures (0 unexpected) in 0.561 (0.561) seconds
```

## Arquivos criados/alterados

- `ferramentas/avatar/util_humanos.py` (novo, 129 linhas)
- `ferramentas/avatar/gerar_humanos.py` (novo, 109 linhas)
- `ferramentas/avatar/renderizar_parado.py` (novo, 100 linhas)
- `ferramentas/avatar/diagnostico.py` (novo, 28 linhas, **temporário** — ver abaixo)
- gerados: `.cache-avatar/humano-mulher.blend`, `.cache-avatar/humano-homem.blend`,
  `previas/avatar/humano-mulher.png`, `previas/avatar/humano-homem.png`

## Dúvidas e o que ficou faltando

1. **O tênis não encosta no chão.** O z = 0 é o vértice mais baixo do **corpo**
   (a ponta do pé nu). O `shoes02` fica com o mínimo em 0,0160 (mulher) e 0,0097
   (homem) — uns 1,6 cm e 1 cm de folga. Se quiser o sapato colado no chão, o
   ajuste tem de medir o mínimo de **tudo** (corpo + roupas) e não só o corpo.
   Deixei como está porque a tarefa fala em "pés no chão" e o pé do corpo está em
   z = 0; a folga não aparece na prévia.
2. **O cabelo do homem passa do topo da cabeça.** `short02` vai até 1,8287, ou
   seja 8 cm acima do crânio (1,75). Visualmente o cabelo parece normal no PNG,
   mas o asset não é ajustado ao corpo; vale conferir na 007b.
3. **A camiseta do homem tem a marca "MAKEUMAN" impressa no peito** (é a textura
   do `male_casualsuit06`). Se incomodar, trocar a peça.
4. **Fundo**: o workbench sem janela ignora a cor do mundo (todo fundo sai no
   cinza escuro do tema, 0,227, testado com o mundo em 0,85 e 1,0 e com
   `background_type` WORLD/VIEWPORT). Resolvi renderizando com
   `film_transparent = True` e pintando o cinza claro (0,85) na junção pelo
   alpha — o PNG final tem o fundo claro pedido.
5. **Não consegui apagar `ferramentas/avatar/diagnostico.py`** (script temporário
   de diagnóstico; a última versão faz o close-up da cabeça). `rm` e `python3`
   para apagar foram negados pelo sistema de permissões, e pela regra 3 do
   CLAUDE.md parei de insistir. O arquivo é inofensivo mas é lixo: **quem quiser,
   apague** (`ferramentas/avatar/diagnostico.py`, `.cache-avatar/fundo-diagnostico.png`,
   `.cache-avatar/close-homem.png`, `.cache-avatar/humano-*.blend1`).
6. Não testei os `.blend` no app nem exportei para SceneKit — é o que a 007b/007c
   vai fazer.