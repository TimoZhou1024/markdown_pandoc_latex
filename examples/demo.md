---
title: "Pandoc 中文 PDF 模板演示"
subtitle: "中文、公式、表格、图表与 Mermaid"
author:
  - "Template Project"
date: "2026-06-16"
toc-title: "目录"
---

# 项目目标

这个示例展示从 Markdown 生成 PDF 时常见的内容：中文段落、英文术语、数学公式、表格、图片、代码块和 Mermaid 图表。

Pandoc 的模板和 defaults 都来自仓库相对路径，因此不需要把文件复制到全局 Pandoc 目录即可运行。

# 中文与混排

中文排版需要稳定的字体、合理的行距、标点处理和 Unicode 支持。This sentence intentionally mixes English with 中文 so that font fallback can be checked.

- 支持有序和无序列表。
- 支持脚注。这里有一个脚注示例。[^note]
- 支持 **加粗**、*强调* 和 `inline code`。

[^note]: 这是脚注内容。

# 数学公式

行内公式：$E = mc^2$。

块级公式：

$$
\int_0^1 x^2\,dx = \frac{1}{3}
$$

矩阵：

$$
A =
\begin{bmatrix}
1 & 2 \\
3 & 4
\end{bmatrix}
$$

还有一些unicode数学符号：∑, ∏, ∂, ∇, ∈, ∉, ∪, ∩。
更多的unicode数学符号还有：∀, ∃, ∄, ∈, ∉, ∋, ∌, ∪, ∩, ⊂, ⊃, ⊆, ⊇, ⊈, ⊉, ⊊, ⊋。
还有比较容易出问题的根号：√, √2, √x, √{x+1}，√{2+y}。


| Metric | Meaning |
| --- | --- |
| grads.txt | Full-network gradient L2 norm, ||∇L(w_t)|| |
| gradient_vector_differences.txt | Adjacent full-gradient vector difference, ||∇L(w_t) - ∇L(w_{t-1})|| |
| gradient_cosine_similarities.txt | Direction similarity between adjacent full-gradient vectors |
| gradient_difference_over_distances.txt | Gradient change over parameter movement, ||∇L(w_t)-∇L(w_{t-1})|| / ||w_t-w_{t-1}|| |


| Metric | Meaning |
| --- | --- |
| `grads.txt` | Full-network gradient L2 norm, $||\nabla L(w_t)||$ |
| `gradient_vector_differences.txt` | Adjacent full-gradient vector difference, $||\nabla L(w_t) - \nabla L(w_{t-1})||$ |
| `gradient_cosine_similarities.txt` | Direction similarity between adjacent full-gradient vectors |
| `gradient_difference_over_distances.txt` | Gradient change over parameter movement, $\frac{||\nabla L(w_t)-\nabla L(w_{t-1})||}{||w_t-w_{t-1}||}$ |

# 表格

Table: 样例表格

| 功能 | 状态 | 说明 |
|---|---:|---|
| 中文 | 通过 | 使用 XeLaTeX 与 CJK 字体 |
| 数学 | 通过 | 支持 LaTeX 公式 |
| Mermaid | 通过 | Lua filter 调用 `mmdc` |

# 图片

![示例架构图](assets/sample-figure.png){ width=80% }

# Mermaid

```mermaid {caption="Markdown 到 PDF 的处理流程"}
flowchart LR
  A[Markdown source] --> B[Pandoc reader]
  B --> C[Lua filters]
  C --> D[LaTeX template]
  D --> E[PDF]
```

# 代码块

```python
def convert(input_file: str, style: str) -> str:
    return f"pandoc --defaults defaults/{style}.yaml {input_file}"
```
