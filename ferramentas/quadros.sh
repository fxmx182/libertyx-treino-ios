#!/bin/bash
# Exporta as posições das juntas (do Core) de um exercício, quadro a quadro.
# Uso: ferramentas/quadros.sh Dados/exercicios/x.json [quadros=48]
# Saída: .cache-avatar/quadros/<id>.json (mesmo formato do `previa`).
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
ARQUIVO="$1"; QUADROS="${2:-48}"
mkdir -p "$RAIZ/.cache-swift" "$RAIZ/.cache-avatar/quadros"
ID="$(basename "$ARQUIVO" .json)"
docker run --rm --name "treino-quadros-$$" \
  --user "$(id -u):$(id -g)" -e HOME=/tmp --cpus 4 --memory 4g \
  -v "$RAIZ:/projeto" -v "$RAIZ/.cache-swift:/projeto/Core/.build" \
  -w /projeto/Core mirror.gcr.io/library/swift:latest \
  timeout 600 swift run previa "/projeto/$ARQUIVO" "$QUADROS" > "$RAIZ/.cache-avatar/quadros/$ID.json"
echo "JSON: .cache-avatar/quadros/$ID.json"
