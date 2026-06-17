---
title: "综合测试"
subtitle: "中文、数学、表格、图片、Mermaid 与代码"
author:
  - "Test Suite"
date: "2026-06-16"
toc-title: "目录"
---

# 中文

这是一份综合测试文档，覆盖模板工程的主要能力。中文和 English mixed text should both be readable.

# 数学

$$
\nabla \cdot \vec{E} = \frac{\rho}{\varepsilon_0}
$$

# 表格

Table: 综合功能表

| 能力 | 输入 | 输出 |
|---|---|---|
| 中文 | UTF-8 Markdown | PDF 文本 |
| 公式 | LaTeX math | 排版公式 |
| 图表 | Mermaid code block | 嵌入式图像 |

# 图片

![示例架构图](assets/sample-figure.png){ width=70% }

# Mermaid

```mermaid {caption="综合流程图"}
flowchart LR
  M[Markdown] --> F[Lua Filter]
  F --> T[LaTeX Template]
  T --> P[PDF]
```

# 代码

```powershell
.\scripts\build.ps1 tests\full.md -Style technical
```
