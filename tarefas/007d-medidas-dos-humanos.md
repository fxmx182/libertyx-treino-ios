# Tarefa 007d — Humanos com as medidas do esqueleto aprovado

A 007c funcionou, mas com as medidas de hoje dos humanos 5 dos 8 exercícios saem
do lugar (ex.: o braço curto da mulher não alcança a barra no chão). Os
exercícios foram aprovados com as medidas do Core padrão, então vamos aproximar
os HUMANOS dessas medidas (são medidas anatômicas normais para 1,75 m).

## O que fazer (só `ferramentas/avatar/`)

1. Em `gerar_humanos.py`, logo depois de `H.create_human(...)` e ANTES de
   `add_builtin_rig` e das roupas (o rig e as roupas se ajustam à malha), aplique
   alvos de medida do MakeHuman com `TargetService.load_target(corpo, caminho,
   weight=p)`. Os alvos ficam em
   `externos/home/.config/blender/4.2/extensions/user_default/mpfb/data/targets/`:
   - `arms/measure-upperarm-length-incr|decr.target.gz` → ombro→cotovelo = **0,29**
   - `arms/measure-lowerarm-length-incr|decr.target.gz` → cotovelo→punho = **0,26**
   - `legs/measure-upperleg-height-incr|decr.target.gz` → coxa→joelho = **0,42**
   - `legs/measure-lowerleg-height-incr|decr.target.gz` → joelho→tornozelo = **0,40**
   (medidas pelas cabeças dos ossos como na 007c, DEPOIS de escalar para 1,75 m.)
   Ache os pesos por busca (bisseção, p entre 0 e 1, `incr` se falta, `decr` se
   sobra), repetindo: aplica pesos → rig temporário → escala → mede. Tolerância
   ±0,015 m. Se algum peso bater em 1 sem chegar, pare nele e anote.
   Dica: pode ser mais rápido criar um script só de busca que imprime os pesos, e
   depois fixar os pesos achados em `gerar_humanos.py` (um dicionário por sexo).
2. Gere os dois `.blend` de novo, rode `renderizar_parado.py` e OLHE: o corpo
   tem de continuar com cara de gente normal (braço não pode ficar de gorila).
3. Rode `medir_proporcoes.py` para os dois corpos (atualiza `Dados/avatar/`).
4. Rode `ferramentas/testar.sh` (tem de passar).

No relatório: pesos achados, medidas antes/depois (tabela) e a sua opinião
sobre a aparência. Arquivos ≤ ~200 linhas. Entrega: `tarefas/007d-relatorio.md`.
