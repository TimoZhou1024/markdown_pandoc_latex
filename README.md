# Pandoc Markdown PDF Templates

This project provides portable Pandoc templates, defaults, Lua filters, examples, and tests for converting Markdown to polished PDF documents with strong Chinese, math, table, figure, and Mermaid support.

The repository is designed to work from relative paths during development. You can also install selected templates into Pandoc's user data directory later.

## Requirements

- Pandoc 3.x
- A LaTeX distribution with `xelatex`
- LaTeX packages commonly included in TeX Live or MiKTeX: `ctex`, `xeCJK`, `fontspec`, `geometry`, `fancyhdr`, `titlesec`, `tcolorbox`, `longtable`, `booktabs`, `hyperref`
- Node.js and Mermaid CLI (`mmdc`) for Mermaid diagrams
- Optional: Poppler `pdftoppm` for visual PDF checks
- Optional: `rsvg-convert` if you want to embed SVG files directly through Pandoc/LaTeX; the bundled tests use PNG/PDF-friendly assets by default.

Install Mermaid CLI:

```powershell
npm install -g @mermaid-js/mermaid-cli
```

## Quick Start

PowerShell:

```powershell
.\scripts\build.ps1 examples\demo.md -Style technical
```

POSIX shell:

```sh
./scripts/build.sh examples/demo.md technical
```

Raw Pandoc:

```sh
pandoc examples/demo.md \
  --template templates/chinese-pdf.latex \
  --lua-filter filters/code-paths.lua \
  --lua-filter filters/unicode-math-text.lua \
  --lua-filter filters/mermaid.lua \
  --citeproc \
  --defaults defaults/technical.yaml \
  -o output/demo.pdf
```

## Styles

- `default`: general Chinese document
- `academic`: report/paper style with numbering, table of contents, list of figures, and list of tables
- `technical`: modern technical document style inspired by projects such as Eisvogel
- `minimal`: clean low-decoration Chinese layout

## Template Language

Use `template-language` to switch built-in template labels independently from the visual style:

```yaml
template-language: zh   # or en
```

- `zh` keeps the current Chinese labels such as `目录`, `图`, `表`, `插图`, `表格`, and `摘要`
- `en` switches those labels to `Contents`, `Figure`, `Table`, `List of Figures`, `List of Tables`, and `Abstract`

This is a label-only localization switch. It does not change the current XeLaTeX + `ctexart` baseline, so mixed Chinese and English content continues to compile under the same template.

Example in Markdown front matter:

```yaml
---
title: "Bilingual Report"
template-language: en
---
```

Example in a defaults file:

```yaml
variables:
  document-style: academic
  template-language: en
```

Existing explicit Pandoc metadata still overrides the automatic language labels:

- `toc-title` overrides the localized table-of-contents title
- `biblio-title` overrides the localized bibliography title

## File Placement

For development and tests, keep all files in this repository and call Pandoc through the supplied scripts or `--defaults` files.

For user-level Pandoc installation, copy templates into Pandoc's user data directory:

- Windows: `%APPDATA%\pandoc\templates`
- macOS/Linux: run `pandoc --version` and check the printed user data directory, then place templates under its `templates/` subdirectory

Filters and defaults are best kept with this project and referenced by explicit paths. For documents outside the repository, prefer the supplied build scripts, which resolve the template, filters, and resource paths automatically.

The language switch is template metadata, not an installation detail. It works the same whether you use the template from this repository or copy it into Pandoc's user data directory.

The build scripts also normalize paths so documents can live outside the repository while still resolving shared assets and defaults correctly.

## Mermaid

Use fenced code blocks with the `mermaid` class:

````markdown
```mermaid
flowchart TD
  A[Markdown] --> B[Pandoc]
  B --> C[PDF]
```
````

The Lua filter renders diagrams with `mmdc` and embeds the generated image in the PDF. Configure it in document metadata or defaults:

```yaml
mermaid-format: pdf
mermaid-theme: default
mermaid-background: transparent
mermaid-scale: 1
mermaid-command: /optional/path/to/mmdc
```

If `mmdc` is not available, the build fails with a clear error.

## Code Blocks

Pandoc's native syntax highlighting is used by default. The LaTeX template styles Pandoc's generated `Shaded` blocks, so normal Markdown code fences do not need to change.

Customize code block appearance with metadata or defaults:

```yaml
code-block-style: boxed        # boxed, subtle, or plain
code-block-background: F3F6FA  # HTML hex without '#'
code-block-border: 8BB3D9
code-block-radius: 1.5mm
code-font-size: "\\small"
```

The project intentionally does not use `minted`, so builds do not require Python/Pygments or `--shell-escape`.

## Unicode Math Symbols

The `filters/unicode-math-text.lua` filter detects Unicode math symbol ranges in normal text and wraps those symbols as LaTeX math. This lets documents use symbols such as `∑`, `∏`, `∂`, `∇`, `∈`, `∉`, `∪`, `∩`, `≤`, `≥`, `→`, `∀`, `∞`, and `√` outside explicit `$...$` math spans.

The filter rewrites normal text nodes and applies a small compatibility pass to math spans/display math for Unicode square-root shorthand. Code blocks and inline code are left unchanged; choose a `monofont` with the needed glyph coverage if code examples must contain Unicode math symbols. Final glyph coverage for rewritten text still depends on the LaTeX math font; use the `mathfont` variable if a document needs a specialized math font.

The square root symbol `√` is handled specially because the raw Unicode radical and single-character roots can sit too low in some math fonts. A standalone `√` is rendered as a real LaTeX radical with an invisible radical height guard. `√2` and `√x` are converted to standard LaTeX roots with the same radical height guard, while `√{x+1}` is converted to `\sqrt{x+1}` directly.

## Tests

Run all test documents:

```powershell
.\scripts\test.ps1
```

or:

```sh
./scripts/test.sh
```

Test PDFs are written to `output/tests/`. Each test document is rendered with all built-in styles: `default`, `academic`, `technical`, and `minimal`.

If `pdftoppm` is available, the scripts render the first page of each generated PDF into `output/tests/rendered/` for visual inspection.

## Future Work

- Package this as an independent CLI so users do not need to manage Pandoc defaults and template paths manually.
- Provide a containerized build environment with pinned Pandoc, TeX Live/MiKTeX, Mermaid CLI, and fonts.
- Add font detection and automatic fallback recommendations.
- Add CI that builds all test PDFs and uploads artifacts.
- Extend the style system to DOCX, HTML, and EPUB.
- Add deeper cross-reference, bibliography, glossary, and index support.
