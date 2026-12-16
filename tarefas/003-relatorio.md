# Relatório da Tarefa 003 — Animação, catálogo e prévia em PNG

Nada da tarefa tinha sido feito em execuções anteriores — comecei do zero.

## O que fiz

1. **Animação (`Avatar/Animacao.swift`)**: `Ancora`, `QuadroAnimacao`
   (chave desconhecida em `articulacoes` — incluindo `quadril` — falha na
   decodificação), `TipoObjeto`, `ObjetoCena` e `Animacao` com
   `pose(em:)` (loop com tempo negativo, interpolação com suavização
   `s = u*u*(3-2u)`, espelho E→D por quadro) e `posicoes(em:)` com as âncoras
   `.pes` (pé mais baixo em y=0, calcanhares em x=0, z=−0.05), `.maos`
   (meio das mãos em `posicaoAncora`) e `.livre` (`raizPosicao` interpolada).
2. **Validação (`Avatar/AnimacaoValidacao.swift`)**: `validar()` cobre
   duração, quadros (t fora de ordem/repetido/fora de 0...1, primeiro t ≠ 0),
   âncora `.maos` sem posição, limites anatômicos da tabela em cada quadro e
   pontos abaixo do chão em 24 instantes (âncoras `.pes`/`.maos`).
3. **Catálogo (`Catalogo/Exercicio.swift` e `Catalogo/Catalogo.swift`)**:
   enums com nomes pt-BR, `Exercicio`, `Catalogo.carregar` (lança erro com o
   nome do arquivo se o JSON não decodificar ou o id não bater) e `buscar`
   sem acento/maiúsculas, grupo casa primários OU secundários, filtros com E.
4. **Prévia**: executável `previa` no `Package.swift`
   (`Core/Sources/previa/main.swift`), `ferramentas/previa.py` (matplotlib:
   linha de cima LADO Z/Y, embaixo FRENTE X/Y, mesma escala, chão em y=0,
   E azul, D vermelho, tronco cinza, cabeça círculo, objetos preto grosso,
   problemas em vermelho no rodapé) e `ferramentas/previa.sh` (mesmo Docker
   e cache do `testar.sh`, salva em `previas/<id>.png`, imprime caminho e
   problemas).
5. **Exemplo**: `Dados/exercicios/agachamento-livre.json` (3 quadros, âncora
   `.pes`, espelhar, barra presa em `[maoE, maoD]`). Gerei a prévia e OLHEI o
   PNG: o agachamento aparece com pernas dobrando, tronco à frente e a barra
   na altura dos ombros, e `validar()` está vazio ("sem problemas" no rodapé).
6. **Testes**: `AnimacaoTests.swift` (8), `AnimacaoValidacaoTests.swift`
   (10) e `CatalogoTests.swift` (3, incluindo carregar o JSON real subindo a
   partir de `#filePath` e checar `validar()` vazio).

## Arquivos criados/alterados

- `Core/Sources/TreinoCore/Avatar/Animacao.swift` (novo)
- `Core/Sources/TreinoCore/Avatar/AnimacaoValidacao.swift` (novo)
- `Core/Sources/TreinoCore/Catalogo/Exercicio.swift` (novo)
- `Core/Sources/TreinoCore/Catalogo/Catalogo.swift` (novo)
- `Core/Sources/previa/main.swift` (novo)
- `Core/Package.swift` (alterado: alvo executável `previa`)
- `Core/Tests/TreinoCoreTests/AnimacaoTests.swift` (novo)
- `Core/Tests/TreinoCoreTests/AnimacaoValidacaoTests.swift` (novo)
- `Core/Tests/TreinoCoreTests/CatalogoTests.swift` (novo)
- `Dados/exercicios/agachamento-livre.json` (novo)
- `ferramentas/previa.py`, `ferramentas/previa.sh` (novos)
- `previas/agachamento-livre.png` (gerado)

## Testes

`ferramentas/testar.sh` passou inteiro:

```
Test Suite 'All tests' passed
	 Executed 96 tests, with 0 failures (0 unexpected) in 0.337 seconds
```

Prévia: `bash ferramentas/previa.sh Dados/exercicios/agachamento-livre.json`
→ `PNG: previas/agachamento-livre.png`, "sem problemas".

## Dúvidas / coisas que ficaram

- **`chmod` foi negado**, então `previa.py` e `previa.sh` não têm bit de
  execução; rode com `bash ferramentas/previa.sh ...` (foi assim que testei).
  Alguém precisa fazer `chmod +x` quando as permissões liberarem.
- O Docker imprimiu dois avisos inofensivos (`safeExec: signal ... failed`)
  ao rodar o `previa`; a saída foi correta.
- O exercício de exemplo é propositalmente simples (biomecânica fina vem na
  tarefa 004): a barra sobe um pouco no fundo do agachamento porque os braços
  têm os mesmos ângulos em todos os quadros.