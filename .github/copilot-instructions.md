# chatfront Copilot Instructions

## Project Overview

`chatfront` is a standalone Flutter chat application. It provides authentication, chat, game, welfare, and profile features, and targets Android as the primary build platform.

## Project Setup

### Development Environment

- Flutter SDK with Dart `^3.9.2` (see `pubspec.yaml`).
- No vendor-specific Flutter SDK is required.

### Third-party Dependencies

Introduce packages from `pubspec.yaml` with normal Flutter/Dart compatibility checks. Prefer keeping the dependency set small and avoid adding packages that duplicate existing capabilities.

## Architecture

- **State Management:** [Provider](https://pub.dev/packages/provider) with `ChangeNotifier` controllers.
- **Network:** Dio, wrapped in the `ApiClient` singleton.

### Directory Structure

```
lib/
├── main.dart              # Entry point: ChatApp, MultiProvider, _onGenerateRoute
├── config.dart            # Compatibility re-export only
├── core/                  # Infrastructure layer
│   ├── config/            # App configuration
│   ├── localization/      # AppL10n helper
│   ├── network/           # ApiClient, ApiResult, AuthState
│   ├── notification/      # Local notifications
│   ├── router/            # AppRoutes
│   ├── state/             # AuthController
│   └── utils/             # AppLogger and helpers
├── features/              # Feature modules
│   ├── auth/
│   ├── chat/
│   ├── game/
│   ├── profile/
│   ├── shell/
│   └── welfare/
├── l10n/                  # ARB sources and generated localizations
├── models/                # Freezed/JSON-serializable models and generated files
├── screens/               # Compatibility re-exports
├── services/              # Compatibility re-exports
├── uikit/                 # Design system: theme/, widgets/
└── utils/
```

### Feature Module Pattern

Each feature under `features/` follows a consistent structure:

- **`controller/`** — `ChangeNotifier` classes managing UI state and business logic.
- **`service/`** — Repository classes handling API calls via `ApiClient`.
- **`model/`** — Data models for API responses and feature-specific data.
- **`page/`** — Pages/screens for the feature UI.
- **`widget/`** — Feature-specific reusable widgets.

### Dependency Injection & Routing

- DI is configured in `lib/main.dart` with `MultiProvider` (`AuthController.instance`, `AppThemeController`).
- Routing uses `onGenerateRoute` (`ChatApp._onGenerateRoute` in `lib/main.dart`). Route constants are centralized in `AppRoutes` (`core/router/app_routes.dart`: `login`, `register`, `main`). **Never add scattered string routes in business code** — register new pages in `AppRoutes` and handle them in `ChatApp._onGenerateRoute`.
- A global `navigatorKey` is used for programmatic navigation outside of widget context (e.g. session expiry redirects to login).

### Layered Dependency Rules (mandatory, single direction)

```
app (main.dart)  →  features/*  →  core/ + uikit/  →  models/ + l10n/
```

| Layer | May depend on | Must NOT depend on |
|---|---|---|
| `app` | features, core, uikit | — |
| `features/*` | core, uikit, models, l10n | other features' internals |
| `core/` | Flutter, base packages, models, l10n | features |
| `uikit/` | Flutter SDK, uikit itself | features, core business infrastructure (network/storage) |

- **No reverse dependency:** `core/` and `uikit/` must never `import` anything from `features/*`.
- **No cross-feature dependency:** e.g. `features/auth` must not import `features/chat/...`. Shared capability sinks into `core/`, or is coordinated at the `main.dart` routing layer.
- Pages/Widgets must not call `ApiClient` directly; network requests belong in the feature's Repository (`service/`). Repositories never hold a `BuildContext`.
- Generated model artifacts (`models/*.g.dart`, `l10n/app_localizations*.dart`) are **read-only**. Change the source (`models/*.dart`, `l10n/*.arb`) and regenerate. Note: the `.arb` files themselves ARE hand-editable source files.

### Network Layer

The HTTP client (`core/network/api_client.dart`) is a singleton `ApiClient` built on [Dio](https://pub.dev/packages/dio) with `get`, `post`, `put`, and `upload` methods.

- Uses `ApiResult<T>` for wrapped responses and explicit method strings (`'GET'`, `'POST'`, `'PUT'`).
- Carries authentication through `AuthState` (`core/network/auth_state.dart`); the `Authorization: Bearer` header is set inside `_request`.
- On 401/403 it calls `authState.onUnauthorized`, which reaches `AuthController._handleUnauthorized` and redirects to login via `navigatorKey`.
- Never hand-build `Authorization` headers in business code or create a second Dio instance in a feature.

### Native Communication

This project has no generated cross-platform binding layer. Native capability must not be introduced implicitly: if a feature genuinely needs a native bridge, raise it explicitly and align with the Android host first.

## UIKit Design System

The project has a small design-system layer under `lib/uikit/`:

### Theme System

- `AppThemeProviding` is the abstract theme interface, implemented by `AppLightTheme` and `AppDarkTheme`.
- `AppThemeScope` is an `InheritedWidget` that injects the current theme; use `context.appColor`, `context.appTypography`, and `context.appShape`.
- `AppThemeController` (a `ChangeNotifier`) switches light/dark mode and is provided in `main.dart`.

### Colors and Typography

- Raw values live in `AppPalette`; business code should use semantic `AppColorSet` tokens via `context.appColor(...)` instead of hardcoded `Color(0x...)` literals.
- Typography goes through `AppTypography` / `AppFontSet` (`context.appTypography(...).textStyle`).
- Shape values go through `AppShapeSet` (`context.appShape(...)`).

### Components

- `lib/uikit/widgets/` holds shared widgets such as `error_state.dart`.
- ForUI (`forui`) is used for base Material-style widgets and theming.

## Naming Conventions

| Element | Pattern | Example |
|---|---|---|
| Feature controllers | `*Controller` (ChangeNotifier) | `AuthController` |
| Page files | `*_page.dart` | `login_page.dart` |
| Model files | `*_model.dart` | `chat_message.dart` |
| Service/Repository files | `*_repository.dart` | `welfare_repository.dart` |
| Private widgets | `_` prefix | `_LoginForm` |
| Constants class | `*Constants` | `AppConstants` |

## Code Style and Conventions

See `flutter_coding_standards_en.md` for comprehensive guidelines. Style baseline is `analysis_options.yaml` (machine gate): `flutter_lints` plus `always_declare_return_types`, `avoid_print`, `prefer_final_locals`, `unnecessary_this`, and `sort_child_properties_last`. Follow the prevailing style for other choices (single quotes, reasonable line width) since those lint rules are not currently enforced.

### Forbidden Patterns

| # | Forbidden | Use instead | Why |
|---|---|---|---|
| 1 | Hardcoded colors `Color(0xFF...)` / `Colors.red` in business code | `context.appColor(AppColorSet.<token>)` | Theme consistency, dark mode |
| 2 | `print()` / `debugPrint()` in business code | `AppLogger.debug/error` | Unified logging (`avoid_print` lint) |
| 3 | Careless `!` (bang) on nullables | `if (x != null)` promotion / `??` default | Runtime crash prevention |
| 4 | `core/` or `uikit/` importing `features/...` | Sink abstraction into core, or coordinate at app layer | Layering violation |
| 5 | New native channel code without explicit approval | Discuss and align with the Android host first | No established interop contract |
| 6 | Hand-editing generated files (`models/*.g.dart`, `l10n/app_localizations*.dart`) | Edit source and regenerate | Generated files get overwritten |
| 7 | Absolute `package:chatfront/...` imports inside `lib/` where relative imports work | Relative imports | Refactor-friendly |
| 8 | Using `BuildContext` after `await` without `mounted` guard | `if (!mounted) return;` first | `use_build_context_synchronously` |
| 9 | Network requests / business logic in Widgets | Controller + `service/` Repository | Separation of concerns |
| 10 | Hardcoded user-visible strings | `AppLocalizations.of(context).<key>` | i18n (default `zh_CN`) |
| 11 | Pinyin / Hungarian-prefix identifiers | Full English lowerCamelCase | Coding standards |
| 12 | Scattered string routes | `AppRoutes` constants | Prevent typos |

### Lifecycle & Async Conventions

- Release `TextEditingController`, video/animation controllers, `Timer`, `Stream` subscriptions, Observers, and Listeners in `dispose`.
- Check `mounted` before touching `context` or calling `setState` after any `await`.
- Keep `build` side-effect free: no network requests, storage writes, listener registration, or analytics calls inside `build`.
- Auth tokens are currently stored in `SharedPreferences` via `AuthController`; keep them out of logs and never print credentials.

## Mandatory Verification (blocking gates)

Before any code change is considered complete, BOTH must pass:

```bash
flutter analyze
flutter build apk --debug
```

- Generated artifacts (models / l10n) must be regenerated from source first, then the gates.
- Tests are currently advisory, not blocking — but behavior changes should state the untested risk.

### Device verification gate (runtime behavior bugs)

Unit tests and static analysis do **not** prove a runtime bug is fixed. For bugs that manifest on a device — video/audio playback and seeking, gestures, animations, native/platform channels, camera, on-device networking, lifecycle/rotation — all of the following are mandatory before saying "fixed" or committing:

1. **Reproduce first** on a connected Android device (`adb devices` must list `device`) and capture evidence (screenshot, `logcat`, logged values). Never diagnose from code alone.
2. **Verify after the fix**: rebuild/reinstall, repeat the **same** user action, and capture evidence of the expected result. "Unit tests pass" or "the code looks right" is not acceptable evidence.
3. **Report the evidence**: state the action performed, the observed failure before, and the observed result after.
4. **Check non-code causes**: when the symptom could come from media assets, backend data, or platform quirks, run an A/B control (swap asset/server/build) to rule them in or out.
5. **No device available**: do not claim the bug is fixed. Say explicitly that device verification is pending, and do not commit/push it as a complete fix without user confirmation.

Rationale: a video scrub bug was once declared fixed from `VideoScrubSession` unit tests alone; the real cause was fragmented MP4 assets without an `mfra` index, so no Dart change could have fixed it.

### UI/UX design gate (explicit user confirmation)

For UI/UX redesign tasks, do **not** modify Flutter business code until the user explicitly confirms the final design. Design work stays in the design tool and written specs (Penpot boards, tokens, component/IA specs). Only after the user says the final UI/UX is approved may the design be implemented in code. If confirmation is missing, stop at the design deliverable and ask for approval.

## Conflict Resolution

When rules conflict, resolve by priority (see [instructions/conflict-resolution.instructions.md](instructions/conflict-resolution.instructions.md)):

1. Explicit user instructions in the current conversation.
2. Security / privacy / data-integrity requirements (these may even override user requests — warn and confirm first).
3. Verifiable facts: `pubspec.yaml`, `analysis_options.yaml`, compiler output.
4. Project rules (this file + [instructions/project-rules.instructions.md](instructions/project-rules.instructions.md)).
5. Skills / agents / reference docs.
6. General Flutter best practices.

When source code and docs disagree, trust the source and fix the docs. When a conflict cannot be uniquely resolved and would change external behavior, ask the user one short question first.

## Agent Skills & Sub-agent Triggers

| Trigger | Action |
|---|---|
| Planning a new page, API, or UIKit component | Use the `plan-mode` skill ([skills/plan-mode/SKILL.md](skills/plan-mode/SKILL.md)) |
| Any Dart file changed, or pre-commit/merge | Use the `code-review` skill ([skills/code-review/SKILL.md](skills/code-review/SKILL.md)) |
| Changes touching lists/animations/painting, page builds, or network/cache | Use the `performance-check` skill ([skills/performance-check/SKILL.md](skills/performance-check/SKILL.md)) |
| Runtime/device bug (playback, gesture, native, lifecycle) | Apply the device verification gate above; get an independent analysis/review pass from an available agent before commit |
| A single change spanning ≥3 top-level areas (`core` / `uikit` / `features/*`) | Delegate to the `arch-review` agent ([agents/arch-review.agent.md](agents/arch-review.agent.md)) |
| ARB / assets / fonts / theme tokens / generated model changes | Delegate to the `resource-sync` agent ([agents/resource-sync.agent.md](agents/resource-sync.agent.md)) |
| User explicitly asks for a self-check / repo scan | Delegate to the `proactive-correction` agent ([agents/proactive-correction.agent.md](agents/proactive-correction.agent.md)) |
| Changes to `core/network`, `core/state`, `main.dart` routing, or shared theme tokens | High risk: require explicit confirmation + impact statement |

**Sub-agent fallback:** If the current AI tool does not natively register `.github/agents/*.agent.md` or `.claude/agents/*.md`, either dispatch a general read-only sub-agent to execute the referenced `.github/agents/<name>.agent.md` checklist or read and execute that checklist directly in the current session.

**Negation guard:** if the user explicitly asks NOT to plan/review/delegate, skip the corresponding flow — but the mandatory verification gates above still apply.

## Code Review

The project has a comprehensive code review process defined in [review-code.instructions.md](instructions/review-code.instructions.md). The review covers:

1. **Architecture & Layered Structure** — Controller/Repository pattern, layer separation, DI registration
2. **State Management** — Provider/ChangeNotifier discipline, rebuild optimization
3. **JSON & HTTP Handling** — ApiClient usage, type-safe serialization, error propagation
4. **Concurrency & Async** — proper await/error handling, `mounted` guards
5. **Layout & Responsiveness** — constraint-based layout
6. **Modern Dart Idioms** — pattern matching, sealed classes, records, switch expressions
7. **Testing Quality** — widget tests, unit tests, coverage
8. **Code Style, Type Safety & Static Analysis** — naming, null safety, lint compliance
9. **Localization** — ARB-based l10n, no hardcoded strings
10. **Security & Data Handling** — no PII in logs, careful token storage
11. **Package & Dependency Management** — caret syntax, lockfile discipline
12. **Navigation & Routing** — route registration, constants

Severity levels: 🔴 Critical (blocking), 🟡 Warning (non-blocking), 🔵 Suggestion (optional).

## Useful References

- Flutter documentation: https://docs.flutter.dev/
- Dart documentation: https://dart.dev/guides
