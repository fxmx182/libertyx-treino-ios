#!/bin/bash
# Roda um script Python dentro do Blender 4.2 (sem janela), com o MPFB e os
# humanos CC0 já instalados em externos/home.
# Uso: ferramentas/blender.sh ferramentas/avatar/script.py [argumentos...]
#   Os argumentos chegam no script depois de "--": sys.argv[sys.argv.index("--")+1:]
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$1"; shift
cd "$RAIZ"
HOME="$RAIZ/externos/home" timeout 1800 nice -n 10 "$RAIZ/externos/blender/blender" \
  -b --python "$SCRIPT" -- "$@" 2>&1 \
  | grep -v -E "^(Fra:|Read prefs|Color management|Blender quit)" || true
