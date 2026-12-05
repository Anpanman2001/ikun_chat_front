---
name: mystar-code-review
description: mystar_flutter 代码审查技能。任意 Dart 文件发生改动，或提交、合并前使用。按致命/警告/建议三级，针对 Flutter add-to-app + Provider + Pigeon + 自研 UIKit 的项目约定审查改动。
---

# mystar_flutter 代码审查

先阅读 `.github/instructions/project-rules.instructions.md`，若本地具备 `.codegraph/` 索引则使用 CodeGraph（`codegraph callers` / `codegraph impact`）检查调用方和影响范围，否则使用 `grep` / IDE 引用查找代替。发现优先，按严重度列出文件与行号；无发现时明确说明残余风险。

> 如需产出完整的、按 13 个类别分级的正式审查报告（写入 `.tmp/`），改用
> [review-code.instructions.md](../../instructions/review-code.instructions.md) 定义的完整流程。
> 本技能用于日常改动的快速项目合规审查。

## 致命问题（阻断）

- `core` 或 `uikit` 反向依赖 `features`，或 feature 页面绕过 Controller/Repository 直接访问网络。
- Pigeon Dart/Kotlin/Swift/ETS 签名不一致，或新增裸 Platform Channel。
- 路由参数未经类型检查导致运行时崩溃，或宿主初始路由无法解析。
- token、验证码、身份标识等敏感数据写入普通偏好（`PreferencesStore`）或输出日志。
- 异步、监听、视频、动画、订阅未释放导致明确崩溃或泄漏。
- 生成文件（`lib/generated/**`、`app_localizations*.dart`）被手工修改但源定义未同步。

## 警告问题（非阻断）

- 新增硬编码路由、颜色、字体、图片路径或用户可见文案。
- 异步后使用 `BuildContext` 未检查 `mounted`。
- `build` 中包含请求、存储、监听注册或埋点副作用。
- Controller 状态更新遗漏 `notifyListeners()`，或并发请求缺少防重入。
- Repository 吞掉异常且没有可诊断日志或明确失败语义。
- 新增资源未同步 ARB（en/zh key 一致）、`pubspec.yaml` 或多主题实现。

## 建议（可选）

- 复杂 Widget 拆为 feature 私有组件。
- 行为变更补充 Controller、Repository 或 Widget 测试；当前不作为阻断项。
- 复用 UIKit 与 core 现有能力，减少重复 helper。

## 验证

必须检查并报告以下两个门禁的结果：

```bash
flutter analyze
flutter build ios --release --no-codesign
```
