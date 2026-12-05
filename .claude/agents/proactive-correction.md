---
name: proactive-correction
description: 主动纠错 Agent。在阶段性完成、提交前，或用户要求“自检/巡检/扫描问题”时使用。从规则自洽性、存量合规性、实现合理性三个维度扫描 mystar_flutter，产出可修复清单。只读报告，不修改代码。
tools: Read, Grep, Glob, Bash
---

请先读取并严格遵循以下规范文件执行只读巡检，不得修改任何文件：

1. `.github/agents/proactive-correction.agent.md`（巡检清单与输出格式）
2. `.github/instructions/project-rules.instructions.md`（项目主规则）
3. `.github/instructions/conflict-resolution.instructions.md`（冲突裁决优先级）
