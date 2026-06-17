---
title: "Unicode 数学符号测试"
author: "Test Suite"
date: "2026-06-16"
---

# 正文符号

这些符号直接出现在正文中：∑, ∏, ∂, ∇, ∈, ∉, ∪, ∩。

集合关系示例：元素 x ∈ A，元素 y ∉ A，并集 A ∪ B，交集 A ∩ B。

更多 Unicode 数学符号：≤, ≥, ≠, ≈, →, ←, ↔, ∀, ∃, ∅, ∞, ±, ×, ÷, √, √2, √x, √9, ∝, ⊂, ⊆, ⊕, ⊗, ⟂, ⟨, ⟩。

代码块中的内容不由该 filter 改写；如果代码块需要显示 Unicode 数学符号，需要选择覆盖这些字符的等宽字体：

```text
sum prod partial nabla in notin union intersection
```

# 数学模式

行内公式也可以使用 Unicode 符号：$∑_{i=1}^{n} x_i$，$∏_{i=1}^{n} p_i$，$∂f/∂x$，$∇ \cdot F$。

根号对照：正文中的 √ 应保持稳定基线；正文中的 √2、√x、√9 和公式中的 $√$、$√x$、$√2$、$√{x+1}$ 会转换为标准根式。

集合公式：

$$
x ∈ A ∪ B,\quad y ∉ A ∩ B
$$

扩展公式：

$$
∀x ∈ A,\quad x ≤ y \Rightarrow f(x) ≈ f(y),\quad A ⊆ B
$$

根式公式：

$$
√x + √{x+1} + \sqrt{x+2}
$$

# 对照写法

同一组符号也可以写成传统 LaTeX 命令：$\sum$、$\prod$、$\partial$、$\nabla$、$\in$、$\notin$、$\cup$、$\cap$。
