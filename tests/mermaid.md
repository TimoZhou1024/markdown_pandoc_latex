---
title: "Mermaid 测试"
author: "Test Suite"
date: "2026-06-16"
mermaid-theme: neutral
---

# Flowchart

```mermaid {caption="流程图测试"}
flowchart TD
  A[开始] --> B{条件}
  B -->|是| C[执行]
  B -->|否| D[跳过]
  C --> E[结束]
  D --> E
```

# Sequence Diagram

```mermaid {caption="时序图测试"}
sequenceDiagram
  participant User
  participant Pandoc
  participant TeX
  User->>Pandoc: markdown
  Pandoc->>TeX: latex
  TeX-->>User: pdf
```

# Class Diagram

```mermaid {caption="类图测试"}
classDiagram
  class Template {
    +string name
    +render()
  }
  class Filter {
    +transform()
  }
  Template --> Filter
```
