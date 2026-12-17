# Tarefa 011b — A tela do exercício: séries, descanso e "Exercício realizado"

É o coração do app. Use a `SessaoDeExercicio` do Core (tarefa 010) e o tema
da 011a. Tudo numa tela só, sem precisar rolar no iPhone comum.

Crie a sessão ao abrir a tela com `inicio: .now` (senão o tempo total não
conta a 1ª série).

## Layout de `ExercicioView`
1. **Topo**: nome do exercício (grande), chips dos músculos, "3 × 8–12".
2. **Centro — o anel** (≈ 260 pt):
   - Em série: anel cheio em ouro fraco; no meio "SÉRIE" pequeno, "2/4"
     enorme (rounded), e embaixo "8–12 reps".
   - Em descanso: o anel vira contagem regressiva em ouro (traço 14 pt,
     ponta arredondada, `trim` animado), no meio "1:00" enorme
     (`monospacedDigit`) e "DESCANSO"; abaixo do anel três botões redondos:
     "−15", "Pular", "+15".
   - Use `TimelineView(.periodic(from: .now, by: 0.25))` e chame
     `sessao.atualizar(em:)`; o tempo vem do relógio (não de contador).
   - Quando o descanso acaba: vibração `.success`, som curto (se ligado em
     Ajustes, `AudioServicesPlaySystemSound`), e o anel volta para "série"
     com uma animação de pulso.
3. **Fileira de séries**: bolinhas 1…N; feitas = ouro cheio com ✓, atual =
   contorno pulsando, futuras = contorno fraco. Botões pequenos "−" / "+"
   ao lado mudam o total (`mudarTotalDeSeries`).
4. **Registro opcional** (uma linha discreta): "Reps [10]  Peso [20 kg]"
   com campos numéricos que já vêm com os valores da série anterior (ou do
   `ultimoRegistro` do histórico). Pode deixar em branco.
5. **Botão principal** (`BotaoOuro`, largura toda, alto): em série
   "Concluir série 2"; em descanso "Pular descanso"; durante o descanso o
   botão fica secundário.
6. **"Como fazer"**: botão no topo (ícone `info.circle`) que abre uma folha
   (`sheet`, `.presentationDetents([.medium, .large])`) com execução
   numerada, dicas, erros comuns e respiração.
7. Desfazer: menu `…` no topo com "Desfazer última série" e "Recomeçar".

## Exercício realizado
Ao concluir a última série → tela cheia por cima (`fullScreenCover`):
- Selo grande: círculo em ouro com `checkmark` que entra com
  `.symbolEffect(.bounce)` e confete simples (partículas desenhadas com
  `Canvas`/`TimelineView`, ouro e bege, ~1,5 s).
- "Exercício realizado!" e o nome.
- Resumo em 3 cartões: séries, repetições (ou "—"), tempo total (m:ss);
  volume em kg se houver.
- Botões: "Concluir" (salva o `RegistroDeExercicio` no `HistoricoStore` e
  volta para a lista, que mostra o ✓) e "Fazer mais uma série".

## Detalhes que fazem diferença
- Tela acesa enquanto `ExercicioView` está aberta
  (`UIApplication.shared.isIdleTimerDisabled = true`; volta a `false` ao sair).
- Notificação local quando o descanso acaba com o app em segundo plano:
  agende um `UNTimeIntervalNotificationTrigger` no início do descanso
  ("Descanso acabou — hora da série 3 de 4"), cancele ao pular/ajustar/
  terminar/sair. Peça permissão na 1ª vez que um descanso começar.
- Sair no meio (voltar) pergunta "Sair do exercício? As séries feitas não
  serão salvas." — ou salve as séries feitas como parcial; escolha uma e
  explique no relatório.
- Descanso padrão vem de Ajustes; séries do Ajustes ou do exercício.
- Acessibilidade: o anel com `accessibilityLabel` ("Descanso, faltam 42
  segundos"), botões com rótulo, Dynamic Type sem quebrar o layout.

Arquivos ≤ ~200 linhas (separe Anel, FileiraDeSeries, TelaRealizado, Confete,
NotificacaoDeDescanso…). Lógica no Core; o App só desenha.
O App não compila aqui: revise cada API (iOS 17). `ferramentas/testar.sh`
passando. Entrega: `tarefas/011b-relatorio.md`.
