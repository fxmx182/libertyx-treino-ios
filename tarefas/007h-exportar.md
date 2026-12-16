# Tarefa 007h — Exportar os humanos e as animações para o app

## 0. Banco do supino
Em `Dados/exercicios/supino-reto.json`, o banco passa de `posicao` y 0,45 para
**0,39** (as costas do humano afundavam 6 cm). Refaça animar/conferência do
supino nos 2 sexos e confira: não afunda > 2 cm, não flutua, pé no chão.

## 1. `ferramentas/avatar/exportar_humano.py <sexo>` → `App/Resources/Avatar.scnassets/`
- Abre `.cache-avatar/humano-<sexo>.blend`, APAGA a geometria auxiliar do MPFB
  (`bpy.ops.mpfb.delete_helpers` ou equivalente; os modificadores MASK escondem
  essa geometria só no Blender) e qualquer modificador que não seja Armature.
- Texturas: copie para `App/Resources/Avatar.scnassets/texturas/` reduzidas
  para no máximo 1024×1024 (PNG ou JPG), com nomes sem espaço; cada malha
  aponta para elas por caminho RELATIVO.
- Exporta Collada (`bpy.ops.wm.collada_export`) para `humano-<sexo>.dae`:
  rig + corpo + roupas + cabelo + olhos + sobrancelhas, com o skin (armature)
  preservado, sem animação, só ossos que deformam.
- **Verificação obrigatória** (não temos iPhone aqui): num Blender limpo,
  importe o `.dae` (`bpy.ops.wm.collada_import`), confira nº de malhas e
  vértices, que as texturas foram achadas, e que girar um osso
  (`upperarm01.L` 90°) MEXE a malha (compare um vértice do braço antes/depois).
  Renderize `previas/avatar/importado-<sexo>.png` (Workbench, textura) dele.
## 2. `ferramentas/avatar/exportar_animacao.py <id> <sexo>` → `anim-<id>-<sexo>.dae`
- Só o rig (sem malha), com a action do exercício assada em TODOS os quadros,
  ossos com o MESMO nome do modelo. Frame rate 30.
- Verificação: importe num Blender limpo e confira que os ossos têm keyframes e
  que o quadro do meio bate com o `.blend` (posição da cabeça de `wrist.L` e
  de `foot.L` a ≤ 1 cm).
- Gere os 16 (8 exercícios × 2 sexos).
## 3. Tamanho
No relatório: tamanho de cada arquivo e o total de `Avatar.scnassets`. Meta:
total ≤ 40 MB. Se passar, diga o que mais pesa.

Não mexa em `App/Sources` (é a próxima tarefa). Arquivos ≤ ~200 linhas.
Entrega: `tarefas/007h-relatorio.md`.
