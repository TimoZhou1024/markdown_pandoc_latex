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
  tests/full.md \
  tests/localization.md
do
  base=$(basename "$test_file" .md)
  for style in default academic technical minimal
  do
    if [ "$base" = "localization" ]; then
      for language in zh en
      do
        pandoc \
          --defaults "$ROOT/defaults/$style.yaml" \
          --template "$ROOT/templates/chinese-pdf.latex" \
          --lua-filter "$ROOT/filters/code-paths.lua" \
          --lua-filter "$ROOT/filters/unicode-math-text.lua" \
          --lua-filter "$ROOT/filters/mermaid.lua" \
          -V "template-language=$language" \
          --resource-path ".:$ROOT/tests:$ROOT:$ROOT/examples:$ROOT/assets" \
          "$ROOT/$test_file" \
          -o "$OUT_DIR/$base-$style-$language.pdf"
      done
    else
      "$ROOT/scripts/build.sh" "$test_file" "$style" "$OUT_DIR/$base-$style.pdf"
    fi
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
