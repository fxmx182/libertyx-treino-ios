#!/bin/bash
# Gera a prévia PNG de um exercício: previa (Docker) -> previa.py (matplotlib).
# Uso: ferramentas/previa.sh Dados/exercicios/x.json [quadros=8]
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
ARQUIVO="$1"; QUADROS="${2:-8}"
mkdir -p "$RAIZ/.cache-swift" "$RAIZ/previas"
JSON="$(docker run --rm --name "treino-previa-$$" \
  --user "$(id -u):$(id -g)" -e HOME=/tmp \
  --cpus 4 --memory 4g \
  -v "$RAIZ:/projeto" \
  -v "$RAIZ/.cache-swift:/projeto/Core/.build" \
  -w /projeto/Core \
  mirror.gcr.io/library/swift:latest \
  timeout 600 swift run previa "/projeto/$ARQUIVO" "$QUADROS")"
TMP="$(mktemp)"
printf '%s' "$JSON" > "$TMP"
ID="$("$RAIZ/.venv/bin/python" -c 'import json,sys; print(json.load(open(sys.argv[1]))["id"])' "$TMP")"
PNG="$RAIZ/previas/$ID.png"
"$RAIZ/.venv/bin/python" "$RAIZ/ferramentas/previa.py" "$PNG" < "$TMP"
rm -f "$TMP"
echo "PNG: $PNG"