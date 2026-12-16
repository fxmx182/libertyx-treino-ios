# Tarefa 007h3 — Exportação: formas do corpo e cabelo

A auditoria olhou as duas imagens de importação:
- `importado-homem.png`: **quebrado** — o rosto aparece no peito e o cabelo/olhos
  flutuam acima. Causa provável: o Collada NÃO exporta shape keys; os alvos de
  medida (braço, perna, tronco — `TargetService.load_target`) e os macros
  ficam como shape keys, então sai a malha BASE enquanto o rig e as roupas foram
  ajustados ao corpo modificado.
- `importado-mulher.png`: corpo certo, mas **sem o rabo de cavalo**.

1. Em `exportar_humano.py` (na cópia em memória), ANTES de apagar vértices:
   aplique as shape keys na malha (`TargetService.bake_targets(corpo)` ou
   "nova forma a partir da mistura" + apagar as shape keys, deixando a mistura
   como base). Confira: as coordenadas dos vértices exportados batem com a malha
   avaliada do `.blend` (±1 mm).
2. Cabelo: descubra por que o `ponytail01` não aparece (não exportado? material
   com transparência? textura com alfa?). O cabelo usa textura com ALFA: no
   material exportado, a textura difusa precisa estar ligada também à
   transparência (Collada `<transparent>`); confira no XML do `.dae`.
3. Refaça os dois `.dae`, a verificação por importação e as duas imagens
   `importado-<sexo>.png`, e OLHE: têm de ficar iguais a `humano-<sexo>.png`
   (cabelo incluído).
4. As animações JSON não mudam (o rig é o mesmo), mas rode de novo a verificação
   delas contra o modelo novo.

Entrega: acrescente ao `tarefas/007h-relatorio.md` uma seção "007h3".
