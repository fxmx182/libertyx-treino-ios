#!/bin/bash
# Compila e testa o pacote Core no Swift do Linux (Docker), sem precisar de macOS.
# Uso: ferramentas/testar.sh [argumentos extras do swift test, ex.: --filter X]
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
if [ ! -f "$RAIZ/Core/Package.swift" ]; then
  echo "Ainda não existe Core/Package.swift" >&2; exit 1
fi
mkdir -p "$RAIZ/.cache-swift"
exec docker run --rm --name "treino-teste-$$" \
  --user "$(id -u):$(id -g)" -e HOME=/tmp \
  --cpus 4 --memory 4g \
  -v "$RAIZ:/projeto" \
  -v "$RAIZ/.cache-swift:/projeto/Core/.build" \
  -w /projeto/Core \
  mirror.gcr.io/library/swift:latest \
  timeout 600 swift test "$@" 2>&1
