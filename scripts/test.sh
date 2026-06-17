#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT_DIR="$ROOT/output/tests"
RENDER_DIR="$OUT_DIR/rendered"

mkdir -p "$OUT_DIR"
find "$OUT_DIR" -maxdepth 1 -type f -name '*.pdf' -exec rm -f {} +
if [ -d "$RENDER_DIR" ]; then
  find "$RENDER_DIR" -maxdepth 1 -type f -name '*.png' -exec rm -f {} +
fi

for test_file in \
  tests/chinese.md \
  tests/math.md \
  tests/unicode-math.md \
  tests/tables.md \
  tests/figures.md \
  tests/codeblocks.md \
  tests/mermaid.md \
  tests/styles.md \
  tests/full.md
do
  base=$(basename "$test_file" .md)
  for style in default academic technical minimal
  do
    "$ROOT/scripts/build.sh" "$test_file" "$style" "$OUT_DIR/$base-$style.pdf"
  done
done

if command -v pdftoppm >/dev/null 2>&1; then
  mkdir -p "$RENDER_DIR"
  for pdf in "$OUT_DIR"/*.pdf; do
    name=$(basename "$pdf" .pdf)
    pdftoppm -png -f 1 -singlefile "$pdf" "$RENDER_DIR/$name"
  done
  echo "Rendered first pages to $RENDER_DIR"
else
  echo "pdftoppm was not found; skipped visual render checks."
fi
