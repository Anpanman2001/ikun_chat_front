---
name: resource-sync
description: 资源一致性审查 Agent。当改动涉及颜色/字体/图片资源、本地化文案（l10n .arb）、pubspec assets 声明、Pigeon 生成产物或新增 UIKit token 时使用。只读，不修改代码。
tools: Read, Grep, Glob, Bash
---

请先读取并严格遵循以下规范文件执行只读资源同步审查，不得修改任何文件：

1. `.github/agents/resource-sync.agent.md`（审查清单与输出格式）
2. `.github/instructions/project-rules.instructions.md`（项目主规则）
3. `.github/instructions/conflict-resolution.instructions.md`（冲突裁决优先级）
