---
title: "表格测试"
author: "Test Suite"
date: "2026-06-16"
---

# Pipe Table

Table: 功能状态表

| 模块 | 状态 | 备注 |
|---|---:|---|
| 模板 | 通过 | 支持中文和样式变量 |
| defaults | 通过 | 提供多套预设 |
| Mermaid | 通过 | 调用 `mmdc` 生成图片 |

# Grid Table

+----------------+----------+--------------------------------+
| 项目           | 优先级   | 说明                           |
+================+==========+================================+
| 中文字体       | 高       | 必须避免乱码                   |
+----------------+----------+--------------------------------+
| 数学公式       | 高       | 需要支持常用 LaTeX 语法        |
+----------------+----------+--------------------------------+
| 长文本单元格   | 中       | 测试表格内文本换行和页面宽度   |
+----------------+----------+--------------------------------+

# Dense Inline Code Table

| Activation | Loss | Regularization | Best test accuracy | Best test error | Notes |
| --- | --- | --- | --- | --- | --- |
| `relu` | `label_smoothing` | target smoothing `0.1` | `0.7859` | `0.2141` | Baseline for activation comparison |
| `leaky_relu` | `label_smoothing` | target smoothing `0.1` | `0.7982` | `0.2018` | Improves over ReLU |
| `elu` | `label_smoothing` | `nn.CrossEntropyLoss(label_smoothing=0.1)` | `0.7912` | `0.2088` | `Conv2d(3, 32, 3, padding=1)` and `32 x 16 x 16` should stay readable |
