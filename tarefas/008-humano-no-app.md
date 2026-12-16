# Tarefa 008 — O avatar humano no app

O app hoje desenha o manequim de cápsulas (`AvatarView`, `AvatarCena`,
`AvatarTronco`). Troque pelo humano exportado na 007h:
- modelo: `App/Resources/Avatar.scnassets/humano-<corpo>.dae` (+ `texturas/`);
- animação: `App/Resources/Animacoes/anim-<id>-<corpo>.json` (formato da 007h:
  `fps`, `quadros`, `ossos[]` com `nome`, `id`, `constante`, `t[]`, `q[]` =
  transformação LOCAL de cada osso, relativa ao pai, no espaço do `.dae`).
`<corpo>` = `mulher` ou `homem`.

## Parte A — Core (testável aqui)
`Avatar/AnimacaoEsqueletal.swift` (só Foundation; nada de simd, que não existe
no Linux — faça `Quaternio` próprio com `slerp`):
- `struct AnimacaoEsqueletal: Decodable` com o formato acima;
- `func transformacoes(em tempo: Double) -> [String: (t: Vetor3, q: Quaternio)]`:
  quadro = tempo × fps, em laço (módulo `quadros`), interpolando entre o quadro
  de baixo e o de cima (lerp na translação, slerp no quaternion, pelo caminho
  curto); osso `constante` devolve sempre o único quadro;
- `duracao` = quadros / fps.
Testes: decodificar os 16 JSON reais (`../App/Resources/Animacoes/`, caminho a
partir de `Core/`), laço (tempo = duracao dá o quadro 0), meio-caminho entre
dois quadros, slerp com quaternions de sinais opostos, osso constante.

## Parte B — App (SceneKit; não compila aqui, revise linha por linha)
1. `project.yml`: recursos explícitos — `App/Resources/Avatar.scnassets`,
   `App/Resources/Animacoes` (`type: folder`) e `Dados/exercicios` (`type: folder`).
   Leia os JSON por `Bundle.main.url(forResource:withExtension:subdirectory: "Animacoes")`.
2. `HumanoView` (`UIViewRepresentable`, `SCNView`), no lugar do `AvatarView`,
   com os mesmos controles (tocar/pausar, 0,5×/1×, frente/lado, gesto de câmera):
   - cena base de `AvatarCena` (chão, luzes, câmera, fundo) — mantenha;
   - carrega `SCNScene(named: "Avatar.scnassets/humano-<corpo>.dae")` e põe os
     filhos da raiz dele na cena;
   - acha cada nó de osso por `childNode(withName:recursively:)` tentando o
     `id` e depois o `nome` do JSON; guarde os que não achou e mostre a
     quantidade num `print` (ajuda a depurar no CI/aparelho);
   - a cada quadro (`renderer(_:updateAtTime:)`) avança o tempo × velocidade,
     pede `transformacoes(em:)` ao Core e aplica em `simdTransform` de cada nó
     (monte a matriz a partir de `t` e `q`);
   - objetos do exercício (barra, halter, banco, barra fixa): reaproveite
     `AvatarObjetos` para criar a geometria; barra e halter vão presos às MÃOS
     do humano pela MESMA regra de `ferramentas/avatar/objetos_previa.py`
     (posição de mundo dos nós de osso, `presentation.simdWorldPosition`);
     banco e barra fixa parados na `posicao` do JSON do exercício;
   - eixos: o Collada vem em Z para cima e o SceneKit converte para Y para cima;
     o humano olha para +Z, como o Core. Se precisar, ajuste na raiz do modelo
     e explique no relatório;
   - enquadramento da câmera pelos nós de osso ao longo da animação.
3. `Ajustes`: "Avatar" com `Picker` Mulher / Homem (`@AppStorage("corpo")`,
   padrão `mulher`); o detalhe do exercício usa essa escolha.
4. Apague (ou esvazie) o código do manequim que não for mais usado
   (`AvatarTronco`, cápsulas de `AvatarGeometria`). O destaque de músculos
   continua só no texto da seção "Músculos".
5. Se o JSON da animação ou o `.dae` faltar, a tela mostra um aviso em vez de
   travar.

`ferramentas/testar.sh` passando. Arquivos ≤ ~200 linhas.
Entrega: `tarefas/008-relatorio.md` (o que mudou, o que você não conseguiu
garantir sem compilar).
