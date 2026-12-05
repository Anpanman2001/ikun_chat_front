---
name: flutter-add-translation
description: 'Add or update translation entries in ARB localization files and regenerate code. Use when adding new translated strings, updating existing translations, or batch-adding multiple translation keys to app_en.arb and app_zh.arb.'
argument-hint: 'Provide key, Chinese text, and English text for the translation'
---

# Add Translation to ARB Files

Add translation key-value pairs to the project's ARB localization files and regenerate the localization code.

## When to Use

- Adding a new translated string (key + Chinese + English)
- Batch-adding multiple translation keys at once
- Updating an existing translation value

## Input Format

The user provides one or more translation entries. Each entry contains:

- **key**: The translation key (snake_case)
- **zh**: Chinese translation text
- **en**: English translation text
- **placeholders** (optional): Parameters embedded in the text using `{paramName}` syntax

### Single Entry

```
key: activate_service
zh: 激活服务
en: Activate Service
```

### Single Entry with Placeholders

```
key: welcome_user
zh: 欢迎，{name}！
en: Welcome, {name}!
```

### Batch Entries (Table Format)

Use a Markdown table with three columns: `key`, `cn`, `en`. Each row is one translation entry. Process rows **in order**, top to bottom.

```
| key                  | cn           | en                |
|----------------------|--------------|-------------------|
| activate_service     | 激活服务      | Activate Service  |
| deactivate_service   | 停用服务      | Deactivate Service|
| welcome_user         | 欢迎，{name}！| Welcome, {name}!  |
| service_status       | 服务状态      | Service Status    |
```

- The table header row (`key | cn | en`) and separator row (`|---|---|---|`) are required but their exact formatting is flexible.
- Placeholder detection applies to each row individually — if a cell contains `{paramName}`, the `@key` metadata is auto-generated.
- Rows with duplicate keys follow the same duplicate-check logic as single entries.

## Procedure

### 1. Locate ARB Files

The ARB files are at:
- English: `lib/l10n/app_en.arb`
- Chinese: `lib/l10n/app_zh.arb`

Read both files to understand the current content and find the insertion point.

### 2. Check for Duplicates

Search each ARB file for the key. If the key already exists:
- **Skip** this key entirely (do not insert or overwrite).
- Report to the user which key(s) were skipped due to duplication, e.g.: "Skipped duplicate key: `activate_service` (already exists in ARB files)."
- Continue processing remaining entries.

### 3. Insert Translation Entries

Add the new key-value pair to **both** ARB files. Insert the entry **before the closing `}`** of the JSON object, ensuring:

- A comma is added after the preceding entry.
- The key uses the exact string provided by the user.
- If the translation text contains `{paramName}` placeholders, also add a corresponding `@key` metadata entry immediately after the key entry:

```json
"welcome_user": "Welcome, {name}!",
"@welcome_user": {
  "placeholders": {
    "name": {}
  }
}
```

### 4. Regenerate Localization Code

Run the following command in the terminal:

```bash
flutter gen-l10n
```

This regenerates the Dart localization files based on `l10n.yaml` configuration.

### 5. Verify

Check for errors after regeneration. If `flutter gen-l10n` reports errors, diagnose and fix the ARB file syntax (common issues: missing commas, trailing commas, unescaped quotes).

## Rules

- **Do NOT** manually edit files under `lib/l10n/app_localizations*.dart` — they are auto-generated.
- Keys must be valid Dart identifiers in snake_case.
- Both `app_en.arb` and `app_zh.arb` must contain the same set of keys.
- Placeholder metadata (`@key`) must be present in the **template** ARB file (`app_en.arb` per `l10n.yaml`). It is optional but recommended in `app_zh.arb`.

## Usage in Code

After regeneration, use the new key in widgets:

```dart
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// In a widget's build method:
AppLocalizations.of(context).activate_service
```
