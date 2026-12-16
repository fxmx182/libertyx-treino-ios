# Relatório 004b — Alvos (IK), dobradiça e correções dos 6 exercícios

## O que foi feito

### Parte 1 — Core (já estava implementado; conferi, corrigi e testei)

- **Dobradiça (`dobradica: Double?`)** em `QuadroAnimacao`: somada na flexão
  de `raizRotacao` e na flexão de `coxaE`/`coxaD` na interpolação
  (`AnimacaoPose.interpolar`). Resultado: o tronco inclina pelo quadril com a
  coluna reta e as pernas ficam no lugar (o giro da raiz cancela o da coxa na
  direção da coxa).
- **Alvos das mãos (IK)**: `Referencial` (mundo/tronco), `AlvoMao`
  (posição, referencial padrão mundo, cotovelo opcional no referencial do
  tronco), `alvos: [Ponto: AlvoMao]?` só com `maoE`/`maoD` (outra chave = erro
  de decodificação). Espelhamento: só `maoE` presente + `espelhar` ⇒ `maoD` é o
  mesmo com x trocado. Resolução numérica em `BracoIK` (semente geométrica +
  busca por coordenadas, determinístico). A âncora `.maos` não usa alvos.
- **Correção de compilação em `BracoIK.swift`**: `mao.distance(alvo)` →
  `mao.distancia(ate: alvo)`; removi `cosA` sem uso e troquei `var`→`let`
  na semente. Sem isso o Core não compilava.

### Parte 2 — Os 6 exercícios reprovados refeitos (alvos + dobradiça)

Coluna e peito entre −5 e 10 em todos; a inclinação do tronco vem da dobradiça,
nunca de coluna/peito. Para cada um rodei `ferramentas/previa.sh`, olhei o PNG
e conferi as posições 3D com uma saída de depuração temporária em
`previa/main.swift` (removida no fim). Abaixo descrevo o que a prévia MOSTRA.

**levantamento-terra** (duracao 3.5, âncora pes, alvos mundo ±0.23 em x,
dobradiça 80→0→55, coxa 55→0→50). A prévia MOSTRA a barra começando baixa,
sobre o meio do pé, encostada nas canelas, subindo em linha reta vertical até a
altura do quadril e voltando. nas vistas lateral e frontal a barra mantém x e z
iguais; a coluna aparece reta (coluna/peito 0); em cima o corpo fica em pé,
calcanhares no chão. (Mãos alcançam o alvo a ~1 cm.)

**supino-reto** (âncora livre, raizRotacao −90, alvos mundo ±0.28 em x). Na
vista lateral a barra fica acima do banco e sobe/desce em linha reta; na frontal
a barra fica simetricamente em x. A barra embaixo fica sobre o
peito e em cima, acima dos ombros com braços quase estendidos; o dorso fica
apoiado reto no banco; os pés apoiam no chão. Os dois alvos são alcançados
exatamente. **Aviso honesto**: a barra embaixo foi colocada ~21 cm acima do
ponto `peito` (não 8–12), porque o braço do avatar não fecha abaixo de ~17,6 cm
da articulação do ombro (cotovelo máx. 150°) — o alvo literal a 17 cm do ombro é
fisicamente inalcançável e a IK trocava posição do cotovelo pela da mão. A 21 cm
o antebraço fica vertical com o cotovelo embaixo da mão, como pedido.

**agachamento-livre** (âncora pes, alvos tronco [±0.42,0.17,−0.08], dobradiça
0→32→0, coxa 5→78→5, coluna/peito 0→3→0). A prévia MOSTRA a barra apoiada nos
trapézios, atrás do pescoço, e o tronco inclina para a frente pelo quadril
(dobradiça) com a coluna reta. A coxa desce até quase paralela no fundo; a barra
fica sobre o meio do pé o tempo todo (z dentro de ±0.07 do meio do pé); os
calcanhares ficam no chão. Nada arredondado nas costas.

**remada-curvada** (âncora pes, dobradiça constante 50, alvos mundo
[±0.30,0.60,0.32]→[±0.25,0.82,0.18], joelho 20, coluna/peito 3). A prévia MOSTRA
o tronco parado inclinado (~37° acima da horizontal) com a coluna reta, e só os
braços se mexendo: a barra sai dos braços estendidos (baixa) e sobe até a parte
baixa do abdômen. Calcanhares no chão, joelhos semiflexionados. Tronco idêntico
entre os quadros (dobradiça constante).

**barra-fixa** (âncora maos em [0,2.32,0], cotovelo 8→138). A prévia MOSTRA o
corpo pendurado com braços estendidos embaixo e, em cima, puxado até a cabeça
passar a barra: `cabeca.y` chega a ~2.38 (≥ 2,27 pedido), acima da barra em 2.32.
Os cotovelos dobram e o corpo sobe. Os pés ficam no ar (pendurado), acima do
chão, sem problema de validação. **Aviso honesto**: com a barra em 2.25 (como na
auditoria) a cabeça nunca passaria de ~2.23 (a cabeça fica só ~16 cm acima do
ombro e o braço não encurta abaixo de ~17,6 cm), então subi a barra/âncora para
2.32 para o queixo conseguir passar.

**desenvolvimento-halteres** (âncora pes, alvos tronco [±0.32,0.17,0.05] embaixo
e [±0.20,0.72,0.05] em cima, cotovelo [±0.3,−1,0], coluna/peito 0). A prévia
MOSTRA o halter na altura dos ombros e por fora deles embaixo, com o cotovelo
apontando para baixo (antebraço na vertical), e acima da cabeça sobre os ombros
em cima (braços quase estendidos). Costas retas, calcanhares no chão. O halter
embaixo fica no alcance mínimo (~17,6 cm do ombro), na altura dos ombros; o de
cima fica bem acima da cabeça.

## Arquivos criados / alterados

- `Core/Sources/TreinoCore/Avatar/Alvos.swift` (novo): `Referencial`, `AlvoMao`,
  `direcaoCotovelo`, `espelhado`, `alvosEspelhados`, decodificação de `alvos`.
- `Core/Sources/TreinoCore/Avatar/Animacao.swift`: campos `dobradica` e `alvos`
  + decoder (rejeita chave que não seja maoE/maoD).
- `Core/Sources/TreinoCore/Avatar/AnimacaoPose.swift`: `resolverAlvos` (IK após
  a âncora) e dobradiça embutida na `interpolar`.
- `Core/Sources/TreinoCore/Avatar/BracoIK.swift`: correção de compilação
  (`distancia(ate:)`), remoção de código sem uso.
- `Core/Tests/TreinoCoreTests/AlvosTests.swift` (novo): mão no alvo (mundo/tronco),
  alvo inalcançável, lado do cotovelo, chave inválida, determinismo.
- `Core/Tests/TreinoCoreTests/DobradicaTests.swift` (novo): soma na raiz/coxas,
  pernas no lugar, tronco inclina com coluna reta.
- `Dados/exercicios/`: levantamento-terra, supino-reto, agachamento-livre,
  remada-curvada, barra-fixa, desenvolvimento-halteres (refitos).
- `Core/Sources/previa/main.swift`: depuração temporária ADICIONADA para medir
  posições 3D e **removida no fim** (estado final limpo).

## Resultado dos testes (`ferramentas/testar.sh`)

```
Test Suite 'All tests' passed
	 Executed 105 tests, with 0 failures (0 unexpected) in 0.985 seconds
```

105 testes, 0 falhas (96 anteriores + 9 novos: 6 em `AlvosTests` e 3 em
`DobradicaTests`). Todas as animações dos 6 exercícios passam no `validar()`
("sem problemas" nas prévias).

## Dúvidas / coisas que ficaram faltando

- **Alcance mínimo do braço (~17,6 cm)**: dois alvos pedidos ficam abaixo desse
  alcance (supino embaixo a 17 cm do ombro; desenvolvimento embaixo a 13,9 cm).
  A IK coloca a mão no alcance mínimo apontando para o alvo, então a mão não fica
  a 1 cm do alvo nesses dois casos — fica na posição mais próxima possível.
  No supino isso obrigou subir a barra embaixo um pouco. Se o avatar precisasse
  fechar mais o cotovelo (limite >150°) esses alvos seriam alcançados à risca.
- **barra-fixa**: subí a barra/âncora para 2.32 (de 2.25) para o queixo passar a
  barra, já que com 2.25 a cabeça não alcança 2,27.
- Não testei o `App/` (só compila no CI do macOS); a lógica toda está no `Core`.