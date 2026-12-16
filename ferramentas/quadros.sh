#!/bin/bash
# Exporta as posições das juntas (do Core) de um exercício, quadro a quadro.
# Uso: ferramentas/quadros.sh Dados/exercicios/x.json [quadros=48] [corpo]
#   corpo = mulher|homem usa Dados/avatar/proporcoes-<corpo>.json (precisa da 007c).
# Saída: .cache-avatar/quadros/<id>.json, ou <id>-<corpo>.json com corpo.
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
ARQUIVO="$1"; QUADROS="${2:-48}"; CORPO="${3:-}"
mkdir -p "$RAIZ/.cache-swift" "$RAIZ/.cache-avatar/quadros"
ID="$(basename "$ARQUIVO" .json)"
EXTRA_ARG=(); [ -n "$CORPO" ] && { EXTRA_ARG=("/projeto/Dados/avatar/proporcoes-$CORPO.json"); ID="$ID-$CORPO"; }
docker run --rm --name "treino-quadros-$$" \
  --user "$(id -u):$(id -g)" -e HOME=/tmp --cpus 4 --memory 4g \
  -v "$RAIZ:/projeto" -v "$RAIZ/.cache-swift:/projeto/Core/.build" \
  -w /projeto/Core mirror.gcr.io/library/swift:latest \
  timeout 600 swift run previa "/projeto/$ARQUIVO" "$QUADROS" "${EXTRA_ARG[@]}" > "$RAIZ/.cache-avatar/quadros/$ID.json"
echo "JSON: .cache-avatar/quadros/$ID.json"
