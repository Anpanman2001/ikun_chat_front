# MyStar Flutter Copilot Instructions

## Project Overview

MyStar Flutter is a Flutter module integrated into the MyStar App, which supports three platforms: iOS, Android, and HarmonyOS. This module provides various features that are integrated into the MyStar App, where the native side uses FlutterEngine to launch the corresponding feature pages.

## Project Setup

### Development Environment

The project must be compatible with HarmonyOS, so the Flutter SDK is not the official global version but a HarmonyOS-adapted Flutter SDK.

### Third-party Dependencies

When introducing third-party packages, always check first whether a version compatible with the Flutter HarmonyOS SDK is available. 

To determine if adaptation is needed, inspect the package's `pubspec.yaml`:
- **Only `sdk: dart`** → Pure Dart package, no HarmonyOS adaptation needed.
- **Has `flutter.plugin`** → Contains native platform code, HarmonyOS-adapted version required.

## Architecture

- **State Management:** The project uses [Provider](https://pub.dev/packages/provider) for state management with `ChangeNotifier`.
- **Native Interop:** Data models for communication with the native side are auto-generated using [Pigeon](https://gitcode.com/CPF-Flutter/flutter_packages.git).

### Directory Structure

```
lib/
├── main.dart              # Entry point, MultiProvider setup, MBThemeScope wrapper
├── app.dart               # DI providers (appProviders), routing (onGenerateRoute), ResetService
├── core/                  # Infrastructure layer
│   ├── channel/           # Native ↔ Flutter communication (MethodChannel)
│   ├── constants/         # App-wide constants
│   ├── network/           # Dio-based HTTP client, API response models
│   ├── storage/           # Secure token storage (with HarmonyOS support)
│   └── utils/             # Logger, device info service
├── features/              # Feature modules (each has controller/, service/, model/, page/)
├── uikit/                 # Custom design system (MB-prefixed components)
├── pigeons/               # Pigeon interface definitions (source of truth)
└── generated/             # Auto-generated Pigeon code (DO NOT edit manually)
```

### Feature Module Pattern

Each feature under `features/` follows a consistent structure:

- **`controller/`** — `ChangeNotifier` classes managing UI state and business logic.
- **`service/`** — Repository classes handling API calls via `DioClient`.
- **`model/`** — Data models for API responses and feature-specific data.
- **`page/`** — Flutter widgets (pages/screens) for the feature UI.

### Dependency Injection & Routing

- DI is configured via a `appProviders` list in `app.dart` using `MultiProvider`.
  - `FutureProvider<AppConfig?>` loads native config asynchronously.
  - `ProxyProvider<AppConfig?, DioClient>` initializes the HTTP client after config is available.
  - Feature-specific `ChangeNotifierProvider`s for controllers (route-level Providers are injected in `_buildRoute`).
- Routing uses manual `onGenerateRoute` with named routes. Route constants are centralized in the `AppRoutes` class in `app.dart` (`/splash`, `/login`, `/otp`, `/adasCenter`, `/adasStatistical`). **Never add scattered string routes in business code** — register new pages in `AppRoutes` and handle them in `MyAppContent._buildRoute`.
- The **initial route is driven by the native host** via `platformDispatcher.defaultRouteName`, resolved by `NativeChannel.resolveInitialRoute(...)`.
- A global `navigatorKey` is used for programmatic navigation outside of widget context.
- Cross-page logout/reset goes through `ResetService` (`core/utils/resettable.dart`) + `AppResetService.resetTo(...)`.

### Layered Dependency Rules (mandatory, single direction)

```
app (main.dart / app.dart)  →  features/*  →  core/ + uikit/  →  generated/ + l10n/
```

| Layer | May depend on | Must NOT depend on |
|---|---|---|
| `app` | features, core, uikit | — |
| `features/*` | core, uikit, generated, l10n | other features' internals |
| `core/` | generated, Flutter, base packages | features |
| `uikit/` | Flutter SDK, uikit itself | features, core business infrastructure (network/storage/channel) |

- **No reverse dependency:** `core/` and `uikit/` must never `import` anything from `features/*`.
- **No cross-feature dependency:** e.g. `features/auth` must not import `features/adas_center/...`. Shared capability sinks into `core/`, or is coordinated at the `app.dart` routing layer.
- Pages/Widgets must not call `DioClient` directly; network requests belong in the feature's Repository (`service/`). Repositories never hold a `BuildContext`.
- Generated artifacts are **read-only**: `lib/generated/**` (Pigeon) and `lib/l10n/app_localizations*.dart` (gen-l10n). Change the source (`pigeons/channel_model.dart`, `lib/l10n/*.arb`) and regenerate. Note: the `.arb` files themselves ARE hand-editable source files.

### Network Layer

The HTTP client (`core/network/http_client.dart`) is a singleton `DioClient` built on [Dio](https://pub.dev/packages/dio) with the following characteristics:

- **Three API types** with different base URLs and response formats:
  - `risbff` — Main business API (RIS BFF), returns raw JSON.
  - `ciam` — Authentication API (OAuth2 token endpoint), returns raw JSON.
  - `cnbff` — China BFF API, responses wrapped in `ApiResponse<T>` with a `success` indicator.
- Environment-aware base URLs (prod vs non-prod), determined by `AppConfig.env`.
- Automatic token injection via Bearer header.
- Device-specific headers (platform, app version, VIN, device ID).
- Generic `request<T>()` method with an optional `decoder` callback for JSON deserialization.

### Native Communication (Pigeon)

Pigeon definitions are in `pigeons/channel_model.dart` (single source of truth), and the generated code is in `generated/` for all four targets: Dart (`channel_model.g.dart`), Kotlin, Swift, and ETS (HarmonyOS).

Key interfaces (Flutter → Native, `@HostApi`):
- **`ConfigHostApi`** — Fetches `AppConfig` (env, version, deviceId, VIN, token, userType, ToU state) from native.
- **`LoginTokenHostApi`** — Sends `LoginToken` (access/refresh tokens) to native after login.
- **`LegalHostApi` / `TouHostApi` / `ServiceHostApi` / `TutorialHostApi` / `StoreHostApi`** — Open native legal info / ADAS Terms-of-Use / service overview / tutorial list / product detail pages.
- **`FlutterLifecycleHostApi`** — `onClose()` notifies native to close the Flutter container.
- **`FlutterRootPageStateHostApi`** — Reports whether Flutter is showing its root page.
- **`LoggerHostApi`** — Bridges Flutter log output to native logging system.
- **`AnalyticsHostApi`** — Forwards analytics tracking events to native.

Key interfaces (Native → Flutter, `@FlutterApi`):
- **`CommandFlutterApi`** — Host-driven commands: `reset` / `navigate` / `clearStackOnly` / `onFlutterPageResumed` / `onPop`. Changing these behaviors requires alignment with all three native hosts.

All native communication goes through the `NativeChannel` singleton (`core/channel/native_channel.dart`), which implements `CommandFlutterApi` and wraps the generated Host APIs. **Never create bare `MethodChannel`/`EventChannel`s or call generated Host APIs directly from feature code.** Page visibility relies on `NativeChannel.registerFlutterPageResumedCallback` — always `unregister` in `dispose`.

> **Important:** After modifying `pigeons/channel_model.dart`, regenerate code for ALL four platforms (Dart/Kotlin/Swift/ETS, see `script/`) and notify the three native hosts. Never edit files under `generated/` manually.

### Workflow: adding a new native capability

1. Define the `@HostApi()` / `@FlutterApi()` / data classes in `pigeons/channel_model.dart`.
2. Regenerate `channel_model.g.*` for all platforms.
3. Wrap the call/callback in `NativeChannel`.
4. Sync with native implementations (Android/iOS/HarmonyOS) and verify signature, nullability, and error semantics.

## UIKit Design System

The project has a custom design system under `uikit/` with the `MB` prefix (Mercedes-Benz branding). Key concepts:

### Theme System

- Two themes: `MBTheme.classic` (default) and `MBTheme.max`.
- `MBThemeScope` widget injects the current theme into the widget tree.
- `MBStyleProviding` is the abstract interface implemented by `MBDefaultStyle` and `MBMaxStyle`.
- Access theme values via `MBUIKitManager` singleton: `getColor()`, `getTypography()`, `getShape()`, `gradient()`.

### Colors

- All colors are defined as semantic tokens in `MBColorSet` enum (300+ entries).
- **Always use `MBColorSet.xxx.value()`** instead of hardcoded `Color(0x...)` literals.
- Example: `Container(color: MBColorSet.textStatusSuccessType.value())`

### Typography

- Use `MBTypography` factory methods: `body()`, `title1()`, `heading()`, `overline()`, etc.
- Accessed via the theme system, not hardcoded `TextStyle`.

### Components

- **Buttons:** `MBPrimaryButton`, `MBSecondaryButton` — built on `MBBaseButton` with state management (normal/highlighted/disabled/loading).
- **Text:** `MBText` — custom text widget with style injection and status types (error/medium/success).
- **Effects:** `MBPrimaryEffect`, `MBGlassEffect` — gradient and gloss visual effects.
- **Scoping:** `MBButtonStyleScope`, `MBTextStyleScope` — `InheritedWidget`s for style override at any level.

### Widget Extensions

`uikit/extension/widget_extension.dart` provides convenience methods like `.mbTextStyle()`, `.mbButtonStyle()`, `.primaryEffect()` for wrapping widgets with scope/effects.

## Naming Conventions

| Element | Pattern | Example |
|---|---|---|
| UIKit components | `MB` prefix | `MBPrimaryButton`, `MBColorSet`, `MBTheme` |
| Feature controllers | `*Controller` (ChangeNotifier) | `LoginController` |
| Page files | `*_page.dart` | `login_page.dart` |
| Model files | `*_model.dart` | `login_model.dart` |
| Service/Repository files | `*_repository.dart` | `auth_repository.dart` |
| Private widgets | `_` prefix | `_LoginVideoBackground` |
| Constants class | `MB` prefix + `Constants` | `MBConstants` |

## Code Style and Conventions

See flutter_coding_standards_en.md for comprehensive guidelines. Style baseline is `analysis_options.yaml` (machine gate): 100-char line width, single quotes, relative imports inside `lib/`, explicit return types, strict casts/inference/raw-types.

### Forbidden Patterns

| # | Forbidden | Use instead | Why |
|---|---|---|---|
| 1 | Hardcoded colors `Color(0xFF...)` / `Colors.red` in business code | `MBColorSet.<token>.value()` | Theme consistency, dark mode |
| 2 | Hardcoded asset paths `'assets/xxx.png'` | `ImageAsset.<name>` (`core/utils/image_asset.dart`) | Central asset management |
| 3 | `print()` / `debugPrint()` | `AppLogger.create(tag: 'Xxx')` | Unified logging, forwarded to native (`avoid_print` lint) |
| 4 | Careless `!` (bang) on nullables | `if (x != null)` promotion / `??` default | Runtime crash prevention |
| 5 | `core/` or `uikit/` importing `features/...` | Sink abstraction into core, or coordinate at app layer | Layering violation |
| 6 | Bare `MethodChannel` / `BasicMessageChannel` | Pigeon `*HostApi` via `NativeChannel` | Type safety, single contract source |
| 7 | Hand-editing `lib/generated/**` or `lib/l10n/app_localizations*.dart` | Edit source (`pigeons/`, `*.arb`) and regenerate | Generated files get overwritten |
| 8 | `package:mystar_flutter/...` absolute imports inside `lib/` | Relative imports (`prefer_relative_imports`) | Convention, refactor-friendly |
| 9 | Using `BuildContext` after `await` without `mounted` guard | `if (!mounted) return;` first | `use_build_context_synchronously` |
| 10 | Network requests / business logic in Widgets | Controller + `service/` Repository | Separation of concerns |
| 11 | Hardcoded user-visible strings | `AppLocalizations.of(context).<key>` (zh/en ARB) | i18n (default `zh_CN`) |
| 12 | Pinyin / Hungarian-prefix identifiers | Full English lowerCamelCase | Coding standards |
| 13 | Scattered string routes | `AppRoutes` constants | Prevent typos & host protocol drift |
| 14 | Tokens in `PreferencesStore` or logged in plaintext | `SecureStore` for sensitive data; sanitized logs | Data security |

### Lifecycle & Async Conventions

- Release `TextEditingController`, video/animation controllers, `Timer`, `Stream` subscriptions, Observers, and Listeners in `dispose`.
- Check `mounted` before touching `context` or calling `setState` after any `await`.
- Keep `build` side-effect free: no network requests, storage writes, listener registration, or analytics calls inside `build`.
- Sensitive data (tokens) → `SecureStore` (HarmonyOS branch handled); ordinary preferences/cache → `PreferencesStore` (static helpers incl. `setJson`/`getObject`). Never mix the two.
- Auth tokens are injected by a `DioClient` interceptor from `SecureStore` — never hand-build `Authorization` headers in business code.

## Mandatory Verification (blocking gates)

Before any code change is considered complete, BOTH must pass:

```bash
flutter analyze
flutter build ios --release --no-codesign
```

- Pigeon / ARB / asset changes require running the corresponding generation step first, then the gates.
- Tests are currently advisory, not blocking — but behavior changes should state the untested risk.

## Conflict Resolution

When rules conflict, resolve by priority (see [instructions/conflict-resolution.instructions.md](instructions/conflict-resolution.instructions.md)):

1. Explicit user instructions in the current conversation.
2. Security / privacy / platform-signature / data-integrity requirements (these may even override user requests — warn and confirm first).
3. Verifiable facts: `pubspec.yaml`, `analysis_options.yaml`, Pigeon definitions, compiler output.
4. Project rules (this file + [instructions/project-rules.instructions.md](instructions/project-rules.instructions.md)).
5. Skills / agents / reference docs.
6. General Flutter best practices.

When source code and docs disagree, trust the source and fix the docs. When a conflict cannot be uniquely resolved and would change external behavior, ask the user one short question first.

## Agent Skills & Sub-agent Triggers

| Trigger | Action |
|---|---|
| Planning a new page, API, native capability, or UIKit component | Use the `mystar-plan-mode` skill ([skills/mystar-plan-mode/SKILL.md](skills/mystar-plan-mode/SKILL.md)) |
| Any Dart file changed, or pre-commit/merge | Use the `mystar-code-review` skill ([skills/mystar-code-review/SKILL.md](skills/mystar-code-review/SKILL.md)) |
| Changes touching lists/animations/painting, page builds, network/cache, native channels, or sensitive data | Use the `mystar-performance-check` skill ([skills/mystar-performance-check/SKILL.md](skills/mystar-performance-check/SKILL.md)) |
| A single change spanning ≥3 top-level areas (`core` / `uikit` / `features/*` / `pigeons`) | Delegate to the `arch-review` agent ([agents/arch-review.agent.md](agents/arch-review.agent.md)) |
| ARB / assets / fonts / theme tokens / Pigeon generated artifacts changed | Delegate to the `resource-sync` agent ([agents/resource-sync.agent.md](agents/resource-sync.agent.md)) |
| User explicitly asks for a self-check / repo scan | Delegate to the `proactive-correction` agent ([agents/proactive-correction.agent.md](agents/proactive-correction.agent.md)) |
| Changes to `pigeons/`, `core/network`, `core/channel`, `uikit/core`, or `app.dart` routing | High risk: require explicit confirmation + impact statement |

**Sub-agent fallback:** If the current AI tool does not natively register `.github/agents/*.agent.md` or `.claude/agents/*.md`, either dispatch a general read-only sub-agent to execute the referenced `.github/agents/<name>.agent.md` checklist or read and execute that checklist directly in the current session.

**Negation guard:** if the user explicitly asks NOT to plan/review/delegate, skip the corresponding flow — but the mandatory verification gates above still apply.

## Code Review

The project has a comprehensive code review process defined in [review-code.instructions.md](instructions/review-code.instructions.md). The review covers thirteen categories:

1. **Architecture & Layered Structure** — MVVM + Repository pattern, layer separation, DI registration
2. **State Management** — Provider/ChangeNotifier discipline, rebuild optimization
3. **JSON & HTTP Handling** — DioClient usage, type-safe serialization, error propagation
4. **Concurrency & Async** — Isolate usage, proper await/error handling
5. **Layout & Responsiveness** — Constraint-based layout, no hardware-type branching
6. **Modern Dart Idioms** — Pattern matching, sealed classes, records, switch expressions
7. **Testing Quality** — Widget tests, integration tests, coverage
8. **Code Style, Type Safety & Static Analysis** — Naming, null safety, lint compliance
9. **Localization** — ARB-based l10n, no hardcoded strings
10. **Security & Data Handling** — No PII in logs, secure storage, HTTPS only
11. **Package & Dependency Management** — Caret syntax, lockfile discipline, HarmonyOS verification
12. **HarmonyOS Compatibility** — Plugin compatibility, platform branches
13. **Navigation & Routing** — Route registration, constants, guards

Severity levels: 🔴 Critical (blocking), 🟡 Warning (non-blocking), 🔵 Suggestion (optional).

## Useful References

- Flutter SDK for HarmonyOS: https://gitcode.com/CPF-Flutter/flutter_flutter.git
- Third-Party Library Compatibility Status: https://gitcode.com/CPF-Flutter/docs/blob/main/ThirdpartyLibrarites.en.md
- Flutter Library OpenHarmony Adaptation Check: https://gitcode.com/CPF-Flutter/flutter_samples/blob/master/ohos/docs/07_plugin/flutter_library_ohos_check.en.md