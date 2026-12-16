# Tarefa 004b — Alvos para as mãos (cinemática inversa), dobradiça de quadril e correções

A auditoria da 004 reprovou 6 dos 8 exercícios (só `rosca-direta` e
`elevacao-lateral` passaram). Escrever ângulo por ângulo não está dando a
posição certa da barra. Então o formato ganha duas ferramentas, e depois os
6 exercícios são refeitos com elas.

**Atenção:** o relatório da 004 dizia "barra sobe em linha reta, colada nas
canelas" e "coluna neutra" no levantamento terra, mas na prévia a barra
começa a 1,16 m de altura, atrás do corpo, e a coluna está curvada 110°. Não
descreva o que você queria fazer: descreva o que a prévia MOSTRA. Coluna e
peito com flexão alta = costas ARREDONDADAS, que é o erro mais grave da
musculação.

## Parte 1 — Core

### 1a. Dobradiça de quadril (`dobradica`)

Novo campo opcional `dobradica: Double?` (graus) em `QuadroAnimacao`
(interpolado como os ângulos; ausente = 0). Na pose, ele SOMA o valor na
flexão de `raizRotacao` e também na flexão de `coxaE` e `coxaD`. Resultado: o
tronco inclina para a frente pelo quadril, com a coluna reta, e as pernas
ficam onde estavam. É ASSIM que se inclina o tronco em terra, remada e
agachamento — nunca com flexão de coluna/peito.

### 1b. Alvos das mãos (cinemática inversa)

Novos campos opcionais em `QuadroAnimacao`:

```swift
public enum Referencial: String, Codable { case mundo, tronco }
public struct AlvoMao: Codable, Equatable {
    public var posicao: Vetor3          // onde a MÃO (ponto maoE/maoD) tem de ficar
    public var referencial: Referencial // padrão .mundo
    public var cotovelo: Vetor3?        // direção para onde o cotovelo aponta, no referencial do TRONCO
}
public var alvos: [Ponto: AlvoMao]?     // só maoE e maoD; outra chave = erro de decodificação
```
JSON: `"alvos": {"maoE": {"posicao": [0.25, 0.22, 0.05]}, "maoD": {...}}`.
Espelhar: se `espelhar` e só existe alvo para `maoE`, o da `maoD` é o mesmo
com x trocado de sinal (posição e cotovelo).

- `.mundo`: coordenadas do mundo DEPOIS da âncora (o chão é y=0; com âncora
  `.pes` os calcanhares ficam em x=0, z=−0.05).
- `.tronco`: relativo ao ponto `peito`, nos eixos do peito (gira junto com o
  tronco). Ex.: barra no trapézio = mão em `[0.30, 0.17, -0.10]` no tronco.
- `cotovelo`: vetor no referencial do tronco; padrão `[±1, -1, -0.3]`
  (para fora e para baixo; + no E, − no D).

Cálculo, em `pose(em:)`/`posicoes(em:)`: interpole as posições dos alvos entre
os quadros (mesma suavização) — NÃO interpole os ângulos do braço quando há
alvo. Calcule a pose sem os braços, aplique a âncora, e então resolva cada
braço (ombro flexão/abdução/rotação + cotovelo flexão) para a mão chegar no
alvo. Pode ser numérico (por exemplo, descida de gradiente ou busca por
coordenadas partindo dos ângulos atuais, poucas dezenas de iterações).
Regras:
- alvo alcançável → mão a até 1 cm do alvo;
- alvo longe demais → braço estendido apontando para o alvo;
- o cotovelo fica do lado indicado por `cotovelo`;
- respeite os limites da tabela do `validar()`;
- o mesmo `tempo` sempre dá o mesmo resultado (determinístico);
- a âncora `.maos` não usa alvos (as mãos já são a âncora).
- O `previa` e o app não mudam: eles só chamam `posicoes(em:)`.

Testes novos (`AlvosTests.swift`, `DobradicaTests.swift`): mão no alvo
(mundo e tronco), alvo inalcançável, lado do cotovelo, espelho do alvo,
dobradiça mantendo os pés no lugar e a coluna reta, chave inválida em `alvos`.

## Parte 2 — Refazer os 6 exercícios reprovados

Use alvos para as mãos/barra e dobradiça para inclinar o tronco. Coluna e
peito ficam entre −5 e 10 em todos esses exercícios. Problemas medidos na
auditoria:

- **levantamento-terra** (o pior): barra começa a 1,16 m e atrás do corpo,
  braços para trás, coluna curvada 110°, não termina em pé (joelho 132°).
  Certo: barra (meio das mãos) começa em `[0, 0.22, 0.06]` no mundo (sobre o
  meio do pé, encostada na canela) e sobe RETA até ~`[0, 0.78, 0.06]`, sempre
  com x e z iguais. Embaixo: dobradiça ~50–60, joelhos 45–60, quadril acima
  dos joelhos, ombros um pouco à frente da barra, braços retos e na vertical.
  Em cima: tudo estendido (dobradiça 0, joelhos 0–5), em pé, sem inclinar para
  trás. Mãos a ±0,23 m em x (pegada pouco mais aberta que o quadril).
- **supino-reto**: embaixo a barra fica na altura do quadril/barriga, 0,50 m
  longe da linha do peito; antebraço inclinado 64°; pés não apoiam no chão
  (estão a 4 cm). Certo: barra desce em linha até tocar o peito (mão uns 8–12
  cm acima do ponto `peito`, na altura entre `peito` e os ombros) e sobe até
  em cima dos ombros, braços estendidos; antebraço vertical embaixo
  (cotovelo exatamente embaixo da mão); cotovelos a 45–75° do tronco. Mãos a
  ±0,28 m em x. Pernas: coxas quase na horizontal, joelhos ~90°, canelas na
  vertical, pés planos no chão ao lado do fim do banco (o banco termina no
  quadril; ajuste `posicao`/`tamanho` do banco para o banco ir da cabeça até o
  quadril).
- **agachamento-livre**: barra 0,21 m NA FRENTE do pescoço e 0,14 m abaixo dos
  ombros; coluna curvada 26° no fundo. Certo: mãos com alvo no tronco
  `[±0.30, 0.17, -0.10]` (barra no trapézio, atrás do pescoço), o tronco
  inclina por dobradiça (~30–40 no fundo) e não por coluna, coxa pelo menos
  paralela no fundo, barra sobre o meio do pé o tempo todo, calcanhares no chão.
- **remada-curvada**: tronco inclinado com coluna curvada 75°. Certo:
  dobradiça ~45–55 (tronco 35–45° acima da horizontal), joelhos 15–25,
  coluna 0–5, barra com alvo no mundo saindo dos braços estendidos e subindo
  até a parte baixa do abdômen; tronco parado.
- **barra-fixa**: em cima a cabeça fica 5 cm abaixo da barra. Certo: subir até
  o queixo passar a barra (ponto `cabeca` em y ≥ 2,27).
- **desenvolvimento-halteres**: embaixo o antebraço não fica vertical. Certo:
  alvos no tronco, embaixo mãos ~na altura dos ombros e por fora deles
  (`[±0.32, 0.17, 0.05]`), cotovelo apontando para baixo (`[±0.3, -1, 0]`),
  em cima mãos acima da cabeça sobre os ombros.

Para cada um: prévia, OLHE o PNG, descreva no relatório o que a imagem
mostra (posição da barra em cada vista, costas, pés), ajuste até ficar
certo. `ferramentas/testar.sh` tem de passar inteiro.

## Entrega

`tarefas/004b-relatorio.md`.
