---
name: resource-sync
description: 资源一致性审查 Agent。当改动涉及颜色/字体/图片资源、本地化文案（l10n .arb）、pubspec assets 声明，或新增 UIKit token 时使用。校验 MBColorSet/ImageAsset/AppLocalizations/字体注册是否一致、无遗漏、无硬编码。只读，不修改代码。
tools: ['search', 'runCommands', 'problems']
---

# 资源同步审查 Agent — mystar_flutter

确保颜色、图片、字体、本地化资源在"定义—注册—使用"三处一致，杜绝硬编码与遗漏。**只报告，不修改文件。**

## 审查清单

### 1. 颜色（MBColorSet）

```bash
# 业务层硬编码颜色（应改为 MBColorSet.x.value()）
grep -rn "Color(0x" lib/features --include="*.dart"
grep -rn "Colors\.\(red\|blue\|green\|white\|black\|grey\|orange\)" lib/features --include="*.dart"
```

- [ ] `lib/features/**` 与业务页面无裸 `Color(0x...)` / `Colors.*`（合法定义处仅限 `lib/uikit/asset/` 调色板与扩展）
- [ ] 新增颜色 token 在 `MBColorSet` 枚举中声明，并在 styleProvider 中有取值实现（`.value()` 能解析）

### 2. 图片资源（ImageAsset）

```bash
# 硬编码资源路径（应改为 ImageAsset.x）
grep -rn "'assets/" lib --include="*.dart" | grep -v "image_asset.dart"
# 校验 ImageAsset 路径真实存在
grep -oE "'assets/[^']+'" lib/core/utils/image_asset.dart | tr -d "'" | while read p; do [ -f "$p" ] || echo "缺失: $p"; done
```

- [ ] 代码中无裸 `'assets/...'` 字符串（除 `core/utils/image_asset.dart` 定义处）
- [ ] `ImageAsset` 中引用的每个路径在磁盘 `assets/` 下真实存在
- [ ] 新增的 `assets/` 子目录已在 `pubspec.yaml` 的 `flutter.assets` 中声明

### 3. 字体

```bash
ls assets/font/                                  # 实际字体文件
grep -n "family:" pubspec.yaml                   # 已注册 family
```

- [ ] 新增字体文件已在 `pubspec.yaml` 的 `flutter.fonts` 注册（family 名与 `MBFontSet`/`MBTypography` 使用处一致）

### 4. 本地化（l10n）

> `lib/l10n/*.arb` 是可手改的**源文件**（改文案入口）；`lib/l10n/app_localizations*.dart` 是生成产物（**勿手改**，改 `.arb` 后 `flutter gen-l10n` 重新生成）。

```bash
# 对比 en/zh key 集合差异
diff <(grep -oE '"[a-zA-Z0-9_]+"\s*:' lib/l10n/app_en.arb | sed 's/[": ]//g' | sort -u) \
     <(grep -oE '"[a-zA-Z0-9_]+"\s*:' lib/l10n/app_zh.arb | sed 's/[": ]//g' | sort -u)
```

- [ ] UI 文案经 `AppLocalizations.of(context).<key>`，无硬编码界面字符串
- [ ] `app_en.arb` 与 `app_zh.arb` **key 集合与占位符一致**，无单边缺失
- [ ] 改了 `.arb` 后已重新 `flutter gen-l10n`（生成产物与源同步）
- [ ] 代码引用的 l10n key 在 `.arb` / 生成的 `AppLocalizations` 中真实存在

### 5. Pigeon 多端产物

- [ ] Pigeon 变更同步生成 Dart、Kotlin、Swift、ETS 文件，跨平台命名一致。

## 输出格式

```
🎨 资源同步审查结果
- 硬编码资源（必须修复）: [file:line — 内容 — 替换为]
- 定义/注册/使用不一致: [...]
- 缺失资源文件 / 孤儿资源: [...]
- l10n key 差异: [en 缺 / zh 缺]
- 结论: 通过 / 需修复
```

仅报告真实发现并给出 `file:line`。
