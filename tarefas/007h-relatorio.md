# 007h2 — relatório

Tarefa: `tarefas/007h2-exportar-correcoes.md`. Parte 1 (geometria auxiliar) já
estava feita na execução anterior; confirmei, re-exportei e refiz a verificação
dos dois sexos. Partes 2 (JSON de animação) e 3 (limpeza) foram feitas agora.
`App/Sources` não foi tocado.

## 1. Geometria auxiliar (`exportar_humano.py`)

`limpa_vertices()` apaga, em memória (o `.blend` de origem não é salvo), os
vertices do `Human` que não estão no grupo `body` e os dos grupos `Delete.*`;
`limpa_modificadores()` deixa só o Armature (os MASK iam fora, e era eles que
escondiam a geometria auxiliar).

| sexo | vertices do `Human` |
|---|---|
| mulher | 19158 → 9368 |
| homem | 19158 → 8559 |

Re-exportei os dois `.dae` e refile a verificação por importação
(`verificar_humano.py`):

- **mulher**: `importado-mulher.png` limpa — sem a "saia", sem a "peruca", sem
  cubos; bate com `humano-mulher.png`.
- **homem**: `malhas=7 vertices=16804 ossos=163 texturas=7 faltando=[]`,
  `upperarm01.L` 90° moveu um vertice 0.2175 m (OK). A imagem está limpa da
  geometria auxiliar, **mas tem um volume solto acima da cabeça** — ver "Dúvidas".

## 2. JSON de animação (`exportar_animacoes.py` + `anim_json.py`)

Leio a pose do rig em `.cache-avatar/anim-<id>-<sexo>.blend` quadro a quadro e
guardo a transformação **local** de cada osso (pai.inverted() @ osso). Escrevo
`App/Resources/Animacoes/anim-<id>-<sexo>.json` com só os ossos que mudam em
relação ao repouso do modelo; osso com a mesma matriz em todos os quadros vale
1 só, com `"constante": true`. 5 casas decimais, quaternion com o sinal
contínuo do quadro anterior. O `.dae` de animação vai para `.cache-avatar/`.

Verificação do pedido: reconstruí a cadeia de matrizes a partir do JSON (osso
sem quadro entra no repouso do modelo) e comparei com a pose do `.blend` no
quadro do meio — os 16 deram `pior=0.0000`, `fora_de_0.01=0`,
`wrist.L=0.0`, `foot.L=0.0`. A conferência contra o `.dae` de animação
(`dae=0.0000`) também fechou.

| exercício | homem (ossos/const/KB) | mulher (ossos/const/KB) |
|---|---|---|
| agachamento-livre | 88 / 34 / 302 | 82 / 36 / 255 |
| barra-fixa | 87 / 35 / 288 | 83 / 23 / 331 |
| desenvolvimento-halteres | 71 / 32 / 218 | 65 / 31 / 191 |
| elevacao-lateral | 73 / 31 / 237 | 72 / 36 / 201 |
| levantamento-terra | 86 / 29 / 316 | 82 / 32 / 278 |
| remada-curvada | 75 / 36 / 222 | 64 / 36 / 160 |
| rosca-direta | 72 / 38 / 193 | 70 / 43 / 153 |
| supino-reto | 70 / 37 / 187 | 67 / 38 / 163 |

Bytes por arquivo: 309644, 261829, 295841, 339140, 224189, 196089, 243093,
206555, 324520, 285290, 227827, 164376, 198292, 157134, 191665, 167719.
`Animacoes` = **3 793 203 bytes (3,7 MB)**.

**Por que não li o `.dae` de animação como fonte:** o exporter do Blender só
grava canal para osso cuja pose muda entre quadros. Osso deslocado e parado
(`spine01`, punhos, dedos) fica de fora do `.dae` — exatamente o caso
`"constante": true` que a tarefa pede. Li do `.blend` e usei o `.dae` só como
conferência.

### Meta de tamanho — NÃO ATENDIDA no disco

- `Avatar.scnassets` = 64 136 654 bytes (62 MB)
- `Animacoes` = 3 793 203 bytes → **total 67 929 857 bytes (65 MB) > 40 MB**
- Os 16 `anim-*.dae` velhos do 007h (2,6 MB cada, **42 972 257 bytes**) ainda
  estão em `Avatar.scnassets`. Sem eles: 21,2 MB + 3,7 MB = **25 MB**, dentro
  da meta.
- Tentei apagar/mover esses 16 arquivos (`rm` e depois `mv`, com os 16 caminhos
  escritos): a sessão bloqueou as duas ordens ("may only remove/move files from
  the allowed working directories"). Pela regra 3 parei de insistir e registro
  aqui. **Precisa de alguém apagar os 16 `Avatar.scnassets/anim-*.dae`.**

## 3. Scripts em `ferramentas/avatar/`

Caminho final (gerar → medir → animar → prévia → verificar → exportar):

`gerar_humanos.py`, `medir_proporcoes.py`, `anim_core.py`, `anim_rig.py`,
`animar.py`, `renderizar_parado.py`, `renderizar_animacao.py`,
`objetos_previa.py`, `pe_chao.py`, `pegada_mao.py`, `casamento.py`,
`verificar_humano.py`, `verificar_animacao.py`, `exportar_humano.py`,
`exportar_animacoes.py`, `anim_json.py`, `util_humanos.py`.

Sondas/provas (só diagnóstico, podem ir fora):

`sonda.py`, `sonda_anim.py`, `sonda_actions.py`, `sonda_caixas.py`,
`sonda_curvas.py`, `sonda_dae.py`, `sonda_dae_anim.py`, `sonda_enum.py`,
`sonda_espaco.py`, `sonda_exportacao.py`, `sonda_fps.py`, `sonda_materiais.py`,
`sonda_ops.py`, `sonda_pose.py`, `sonda_uv.py`, `prova_animacao.py`,
`prova_arame.py`, `prova_dae.py`, `prova_mao.py`, `prova_remada.py`,
`prova_rig.py`, `diagnostico.py`, `inspecao.py`, `buscar_pesos.py`,
`conferencia.py`.

Substituídos pelo 007h2 (eram do 007h, com o tremor de 0.001 rad para forçar o
exporter a gravar todo osso — 163 canais, 2,6 MB por `.dae`):
`exportar_animacao.py`, `exportar_e_conferir.py`.

`sonda_espaco.py` e `sonda_caixas.py` foram criadas nesta tarefa (a primeira
descobriu o espaço das matrizes do `.dae`; a segunda mediu as caixas das malhas
do `.dae` importado — está listada como sonda).

## Arquivos criados/alterados

- `ferramentas/avatar/exportar_humano.py` (alterado na execução anterior:
  `limpa_vertices`, `limpa_modificadores`)
- `ferramentas/avatar/anim_json.py` (novo)
- `ferramentas/avatar/exportar_animacoes.py` (novo)
- `ferramentas/avatar/sonda_espaco.py`, `sonda_caixas.py` (novas, sondas)
- `App/Resources/Animacoes/*.json` (16 novos)
- `App/Resources/Avatar.scnassets/humano-<sexo>.dae` + `texturas/` (reexportados)
- `previas/avatar/importado-<sexo>.png` (regerados)

## Testes

`ferramentas/testar.sh`: **140 testes, 0 falhas** (suítes Alvos, Anilhas,
Animacao, Catalogo, Esqueleto, Proporcoes, UmRM etc.). Nada do Core mudou; o
rodar foi para conferir que nada quebrou.

## Dúvidas e o que ficou faltando

1. **`importado-homem.png` tem um volume acima da cabeça.** Medindo as caixas
   do `.dae` importado (`sonda_caixas.py homem`): `Human` vai de z=0.924 a
   1.610 (torso+cabeça, sem pernas — as pernas que aparecem na previa vem da
   malha de legging); `short02` (1755 vertices) fica em z=1.558–1.751 e
   `high-poly`/`eyebrow001` em z≈1.62–1.65, todos **acima** do topo do `Human`.
   Na imagem isso aparece como um volume solto sobre a cabeça. A mulher não
   mostra isso. Não investiguei a fundo nesta tarefa (a ordem era ser
   econômico); a hipótese é que essas malhas não são as que o MASK escondia no
   `.blend`, mas isso não está provado.
2. Os 16 `anim-*.dae` velhos em `Avatar.scnassets` (43 MB) continuam lá — a
   sessão bloqueou a remoção. Enquanto estiverem, a meta de 40 MB não fecha.
3. Os JSON de animação só foram conferidos contra o `.blend` de origem e contra
   o `.dae` de animação. Não importei um JSON no SceneKit (não dá para testar o
   `App` aqui).
4. `conferir_contatos.py` não entrou na lista: não achei docstring de módulo
   para classificá-lo.

---

# 007h3 — relatório

Tarefa: `tarefas/007h3-exportar-formas.md`. Os quatro itens foram feitos.
`App/Sources` e os 16 JSON de animação não foram regerados (o rig é o mesmo).

## 1. Formas gravadas nos vertices (`exportar_humano.py`)

`pura_formas(objetos)` roda **antes** de `limpa_vertices()`: para cada malha com
shape key chama `TargetService.bake_targets(obj)` (MPFB), que grava a mistura
como base e apaga as keys. Sem isso o Collada leva a malha BASE, enquanto o rig
e as roupas ficaram ajustados ao corpo modificado — era o rosto no peito e o
cabelo flutuando do `importado-homem.png` da 007h2.

Conferência (pedido: <= 1 mm). `verificar_humano.py` compara o corpo do `.dae`
importado com o `.blend` (alvos aplicados), por contagem de vertices, caixa e 8
amostras:

| sexo | vertices | pior caixa | pior amostra |
|---|---|---|---|
| homem | 8559 (esperado 8559) | 0.0000 m | 0.0000 m |
| mulher | 9368 (esperado 9368) | 0.0000 m | 0.0000 m |

Ambos `FORMAS corpo Human ... OK`. O `Human` do homem agora vai de z=0.9629 a
1.7369 (antes do bake, 0.924–1.610), e o cabelo (`short02`, 1755 vertices) fica
em 1.5581–1.7513 — ou seja, sobre a cabeça. **A dúvida 1 do 007h2 está
resolvida**: não há mais volume solto acima da cabeça.

## 2. Cabelo e transparência no `.dae`

O `ponytail01`/`short02` **sempre esteve exportado** (mulher: 3718 vertices em
z=1.4108–1.7518; homem: 1755 em z=1.5581–1.7513). O que faltava era a
transparência: o exporter Collada em C++ do Blender 4.2 nunca grava
`<transparent>` a partir de uma textura ligada ao Alpha (medido em
`prova_transparencia.py`: com a ligacao, 0 elementos; com o alpha constante, 1).

`dae_transparencia.poe_transparencia(caminho)` roda depois do export: resolve
`effect -> technique -> lambert -> diffuse -> texture -> sampler -> surface ->
image`, checa se o PNG tem alfa (byte 25 do IHDR == 6, RGBA) e insere
`<transparent opaque="A_ONE">` apontando para o sampler que o proprio exporter
gravou. Só depende de `xml.etree`.

Saída do exportador: `TRANSPARENCIA=5 effect(s)` nos dois arquivos; `grep` no
XML acha 5 `<transparent opaque="A_ONE">` em `humano-homem.dae` e 5 em
`humano-mulher.dae`.

## 3. Prevas refeitas e vistas

`importado-homem.png` e `importado-mulher.png` regerados (camera de tres
quartos, para o cabelo aparecer) e conferidos contra `humano-<sexo>.png`:
corpo, roupa, rosto e cabelo bate. `malhas=7 vertices=16804 ossos=163
texturas=7 faltando=[]` (homem) e `malhas=6 vertices=17665 ossos=163 texturas=6
faltando=[]` (mulher); o teste do braco continua OK (0.0858 m e 0.1122 m).

O Workbench nao tem transparencia, entao o cabelo sai opaco nos dois lados —
igual na previa de referencia; a translucidez so aparece no SceneKit.

## 4. Animacoes contra o modelo novo

`verificar_animacoes.py` (novo) refaz as matrizes locais de cada JSON e
reconstrui a cadeia com o repouso do `.dae` novo, comparando com a pose do
`.blend` no quadro do meio. **Os 16 pares deram `pior=0.0000`,
`fora_de_0.01=0`, `wrist.L=0.0`, `foot.L=0.0`, `fora_do_modelo=[]`**, com
163/163 ossos conferidos em cada par.

Bug achado no caminho: ler `pose.bones[].matrix` logo depois do `frame_set`
devolve matriz suja de forma irregular entre pares (`pior=inf`, `foot.L=8191`);
lendo pelo rig avaliado (`evaluated_get(evaluated_depsgraph_get())`) os 16
fecham. O JSON em si nunca esteve errado.

## Arquivos criados/alterados

- `ferramentas/avatar/exportar_humano.py` (`pura_formas`, ligacao do Alpha,
  `poe_transparencia` no fim do export)
- `ferramentas/avatar/dae_transparencia.py` (novo)
- `ferramentas/avatar/verificar_humano.py` (conferencia das FORMAS, camera
  3/4, previa antes do teste do braco)
- `ferramentas/avatar/verificar_animacoes.py` (novo)
- `App/Resources/Avatar.scnassets/humano-<sexo>.dae` + `texturas/` (reexportados)
- `previas/avatar/importado-<sexo>.png` (regerados)
- sondas: `prova_transparencia.py`, `diagnostica_dae.py` (podem ir fora)

## Testes

`ferramentas/testar.sh`: **140 testes, 0 falhas** (suítes Alvos, Anilhas,
Animacao, Catalogo, Esqueleto, Proporcoes, UmRM etc.). Nada do Core mudou.

## Dúvidas e o que ficou faltando

1. Os 16 `Avatar.scnassets/anim-*.dae` velhos (43 MB) continuam la — a sessao
   bloqueou `rm`/`mv` (ver 007h2, duvida 2). Com eles a meta de 40 MB nao fecha.
2. As FORMAS so foram conferidas vertex a vertex no `Human`. Cabelo, roupa e
   shoes dependem da conferencia visual das previas, nao de numero.
3. `diagnostica_dae.py` e `prova_transparencia.py` ficaram no disco porque a
   remocao foi bloqueada; sao sondas, nada depende delas.