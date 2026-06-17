---
title: "代码块样式测试"
author: "Test Suite"
date: "2026-06-16"
---

# Python

```python
def convert_markdown(input_file: str, style: str = "technical") -> str:
    # 中文注释：生成一个可复现的 Pandoc 命令
    return f"pandoc --defaults defaults/{style}.yaml {input_file} -o output/result.pdf"
```

# PowerShell

```powershell
$Root = Resolve-Path (Join-Path $PSScriptRoot '..')
.\scripts\build.ps1 tests\full.md -Style technical -OutputFile output\tests\full-technical.pdf
```

# YAML

```yaml
code-block-style: boxed
code-block-background: F3F6FA
code-block-border: 8BB3D9
code-font-size: "\\small"
```

# JSON

```json
{
  "template": "templates/chinese-pdf.latex",
  "features": ["中文", "math", "tables", "mermaid", "code blocks"]
}
```

# Long Line

```text
This line is intentionally very long to verify wrapping behavior inside the PDF code block container: E:\markdown_pandoc_latex\examples\demo.md -> E:\markdown_pandoc_latex\output\demo-technical.pdf
```

# Plain Code

```
No language was specified here, but the block should still have consistent spacing and wrapping.
```
