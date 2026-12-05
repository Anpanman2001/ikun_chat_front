---
name: arch-review
description: 架构合规审查 Agent。当单次改动跨 ≥3 个逻辑模块（core/uikit/features/pigeons），或触及分层依赖、原生契约、路由表、网络/渠道基础设施时使用。只读，不修改代码。
tools: Read, Grep, Glob, Bash
---

请先读取并严格遵循以下规范文件执行只读架构审查，不得修改任何文件：

1. `.github/agents/arch-review.agent.md`（审查清单与输出格式）
2. `.github/instructions/project-rules.instructions.md`（项目主规则）
3. `.github/instructions/conflict-resolution.instructions.md`（冲突裁决优先级）
