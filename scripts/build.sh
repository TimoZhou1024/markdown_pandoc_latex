#!/usr/bin/env sh
set -eu

if [ "$#" -lt 1 ]; then
  echo "Usage: scripts/build.sh INPUT.md [default|academic|technical|minimal] [output.pdf]" >&2
  exit 2
fi

INPUT=$1
STYLE=${2:-default}
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

case "$STYLE" in
  default|academic|technical|minimal) ;;
  *)
    echo "Unknown style: $STYLE" >&2
    exit 2
    ;;
esac

command -v pandoc >/dev/null 2>&1 || { echo "pandoc was not found on PATH." >&2; exit 1; }
command -v xelatex >/dev/null 2>&1 || { echo "xelatex was not found on PATH." >&2; exit 1; }
command -v mmdc >/dev/null 2>&1 || { echo "mmdc was not found. Install with: npm install -g @mermaid-js/mermaid-cli" >&2; exit 1; }

if [ "${3:-}" ]; then
  OUTPUT=$3
else
  BASE=$(basename "$INPUT")
  NAME=${BASE%.*}
  OUTPUT="$ROOT/output/$NAME-$STYLE.pdf"
fi

case "$OUTPUT" in
  /*) ;;
  *) OUTPUT="$ROOT/$OUTPUT" ;;
esac

mkdir -p "$(dirname "$OUTPUT")"

if [ -f "$INPUT" ]; then
  INPUT_PATH=$(CDPATH= cd -- "$(dirname -- "$INPUT")" && pwd)/$(basename -- "$INPUT")
else
  INPUT_PATH=$INPUT
fi

INPUT_DIR=$(dirname "$INPUT_PATH")
RESOURCE_PATH=".:$INPUT_DIR:$ROOT:$ROOT/examples:$ROOT/tests:$ROOT/assets"

cd "$ROOT"
pandoc \
  --defaults "$ROOT/defaults/$STYLE.yaml" \
  --template "$ROOT/templates/chinese-pdf.latex" \
  --lua-filter "$ROOT/filters/code-paths.lua" \
  --lua-filter "$ROOT/filters/unicode-math-text.lua" \
  --lua-filter "$ROOT/filters/mermaid.lua" \
  --resource-path "$RESOURCE_PATH" \
  "$INPUT_PATH" \
  -o "$OUTPUT"
echo "Wrote $OUTPUT"
