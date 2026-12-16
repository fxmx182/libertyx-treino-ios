# Tarefa 007h2 — Exportação: tirar a geometria auxiliar e animação compacta

A 007h bateu o limite de turnos (sem relatório). A auditoria olhou
`previas/avatar/importado-mulher.png`: o skin funciona (o braço levanta), MAS o
corpo exportado veio com a geometria auxiliar do MakeHuman — "saia" marrom,
"peruca" na cara e cubos. E cada `anim-*.dae` tem 2,7 MB (43 MB os 16).

## 1. Geometria auxiliar (em `exportar_humano.py`)
No objeto `Human`, antes de exportar (numa cópia, sem salvar o .blend):
- apague todos os vértices que NÃO estão no grupo `body` (sobram 13.380 na
  mulher; `HelperGeometry`, `JointCubes`, `helper-skirt`, `helper-tights`,
  `helper-hair` e os `joint-*` somem);
- apague os vértices dos grupos `Delete.<roupa>` (pele escondida embaixo da
  roupa e do sapato — é o que os modificadores MASK com `invert` faziam);
- remova os modificadores MASK (fica só o Armature).
Exporte de novo e REFAÇA a verificação por importação + `importado-<sexo>.png`.
Olhe a imagem: tem de ser igual a `humano-<sexo>.png`.

## 2. Animação em JSON (troca os `anim-*.dae`)
Formato `App/Resources/Avatar.scnassets/anim-<id>-<sexo>.json`… não: grave em
`App/Resources/Animacoes/anim-<id>-<sexo>.json` (fora do scnassets):
```json
{ "fps": 30, "quadros": 90,
  "ossos": [ { "nome": "upperarm01.L", "id": "<id do nó no .dae>",
               "constante": false,
               "t": [[x,y,z], ...], "q": [[x,y,z,w], ...] } ] }
```
- Para cada osso, a transformação LOCAL (relativa ao nó pai) no MESMO espaço
  dos nós de `humano-<sexo>.dae`. O jeito mais seguro: leia o próprio
  `anim-<id>-<sexo>.dae` que você já exporta (XML: `<animation>` → matrizes
  4×4 por quadro de cada `<channel target=".../transform">`) e decomponha em
  translação + quaternion. Assim o espaço é garantidamente o do Collada.
- Só os ossos que mudam em relação ao repouso do modelo; se o osso tem a mesma
  matriz em todos os quadros, `"constante": true` com 1 quadro só.
- 5 casas decimais. Depois de gerar o JSON, o `.dae` de animação pode ficar em
  `.cache-avatar/` (fora do app).
- Verificação: reconstrua, a partir do JSON, a posição no mundo de `wrist.L` e
  `foot.L` no quadro do meio (multiplicando as matrizes da cadeia, com o repouso
  do modelo para os ossos ausentes) e compare com o `.blend`: ≤ 1 cm.
- Gere os 16. Relatório com o tamanho de cada um e o total de
  `Avatar.scnassets` + `Animacoes` (meta ≤ 40 MB).

## 3. Arrumação
Liste no relatório quais scripts de `ferramentas/avatar/` fazem parte do
caminho final (gerar → medir → animar → renderizar → conferir → exportar) e
quais foram só sondas/provas (a auditoria apaga as sondas).

Não mexa em `App/Sources`. Entrega: `tarefas/007h-relatorio.md`.
