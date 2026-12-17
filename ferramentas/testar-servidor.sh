#!/bin/bash
# Testes do servidor do chat (Node 22, sem dependências) num contêiner.
#   ferramentas/testar-servidor.sh            # node --test em servidor/
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
docker run --rm --user "$(id -u):$(id -g)" --network none --cpus 2 --memory 1g \
  -v "$RAIZ/servidor:/app" -w /app mirror.gcr.io/library/node:22-alpine \
  timeout 300 node --test "$@" 2>&1
