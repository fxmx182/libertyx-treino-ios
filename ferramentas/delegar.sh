#!/bin/bash
# Entrega uma tarefa à IA local (claude-local, Strata :8097) e grava o log.
# Uso: ferramentas/delegar.sh tarefas/001-nome.md [max-turnos]
# Roda sem supervisão: só as ferramentas liberadas abaixo funcionam; o resto é
# negado. --max-turns corta laços (a IA local já repetiu comando negado ~70x).
set -uo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
TAREFA="$1"; TURNOS="${2:-120}"
NOME="$(basename "$TAREFA" .md)"
cd "$RAIZ"
mkdir -p logs
LOG="logs/$NOME-$(date +%Y%m%d-%H%M%S).jsonl"
PERMITIDOS=(Read Write Edit Glob Grep LS TodoWrite
  "Bash(ferramentas/testar.sh:*)" "Bash(./ferramentas/testar.sh:*)"
  "Bash(ferramentas/previa.sh:*)" "Bash(./ferramentas/previa.sh:*)"
  "Bash(bash ferramentas/testar.sh:*)" "Bash(bash ferramentas/previa.sh:*)"
  "Bash($RAIZ/ferramentas/testar.sh:*)" "Bash(bash $RAIZ/ferramentas/testar.sh:*)"
  "Bash($RAIZ/ferramentas/previa.sh:*)" "Bash(bash $RAIZ/ferramentas/previa.sh:*)"
  "Bash(ferramentas/blender.sh:*)" "Bash(./ferramentas/blender.sh:*)" "Bash($RAIZ/ferramentas/blender.sh:*)"
  "Bash(ferramentas/quadros.sh:*)" "Bash(./ferramentas/quadros.sh:*)" "Bash($RAIZ/ferramentas/quadros.sh:*)"
  "Bash(ferramentas/acentuar.py:*)" "Bash(./ferramentas/acentuar.py:*)" "Bash($RAIZ/ferramentas/acentuar.py:*)"
  "Bash(ferramentas/testar-servidor.sh:*)" "Bash(./ferramentas/testar-servidor.sh:*)" "Bash($RAIZ/ferramentas/testar-servidor.sh:*)"
  "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(wc:*)"
  "Bash(grep:*)" "Bash(find:*)" "Bash(mkdir:*)")
echo "log: $LOG"
CLAUDE_CODE_EFFORT_LEVEL="${ESFORCO:-medium}" CLAUDE_CODE_MAX_OUTPUT_TOKENS=16000 env -u CLAUDECODE -u CLAUDE_CODE_ENTRYPOINT -u CLAUDE_CODE_SIMPLE \
  "$HOME/.local/bin/claude-local" --completo \
  -p "Leia CLAUDE.md e depois execute a tarefa descrita em $TAREFA. Parte dela pode já ter sido feita numa execução anterior: confira o que existe e continue. ${EXTRA:-}Ao final escreva o relatório pedido." \
  --setting-sources project \
  --strict-mcp-config \
  --allowedTools "${PERMITIDOS[@]}" \
  --disallowedTools WebFetch WebSearch Task Agent \
  --max-turns "$TURNOS" \
  --output-format stream-json --verbose \
  > "$LOG" 2>&1
echo "fim: código $? — $LOG"
