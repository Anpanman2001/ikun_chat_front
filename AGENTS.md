# mystar_flutter AI 开发入口

本项目以 GitHub Copilot 指令文件作为统一的 AI 规则事实源（Single Source of Truth）：

- **主指令与项目概览**：[.github/copilot-instructions.md](.github/copilot-instructions.md)
- **项目工程主规则**：[.github/instructions/project-rules.instructions.md](.github/instructions/project-rules.instructions.md)
- **冲突裁决优先级**：[.github/instructions/conflict-resolution.instructions.md](.github/instructions/conflict-resolution.instructions.md)
- **技能与审查 Agent**：位于 `.github/skills/` 与 `.github/agents/`

## 开始工作

1. 修改代码前先阅读上述 `.github/` 规则文件。
2. 若本地已建立 `.codegraph/` 索引且安装了 CodeGraph，优先使用 CodeGraph（`codegraph_explore` / `codegraph query` / `codegraph impact`）定位符号、调用链和影响范围；否则降级使用 `grep` / `glob` 搜索。
3. 保持 `Page/Widget -> Controller -> Repository -> DioClient` 单向分层；原生通信仅经由 Pigeon 与 `NativeChannel`；业务 UI 优先使用 UIKit。

## 强制验证门禁

任何代码改动完成前，必须执行并通过以下两项验证：

```bash
flutter analyze
flutter build ios --release --no-codesign
```
