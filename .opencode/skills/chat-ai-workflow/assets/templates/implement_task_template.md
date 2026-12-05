# Task: Implement [Feature Name]

You are a senior Flutter/Dart and Node.js developer with deep chat application expertise.

Please use the following documents as the primary instructions when relevant:

- `projects/chat/CLAUDE.md`
- `domains/flutter/coding-guide.md`
- `shared/guides/phase-gates.md`

Your goal is to **implement [feature name] so that the generated or modified code matches existing repository conventions and correctly satisfies the confirmed requirements**.

This task is for **code generation after the business scope and required inputs are sufficiently clarified**.
Do **not** focus on **unconfirmed business assumptions or unrelated feature expansion**.

---

## Minimum Input Checklist

Before executing this task, try to ensure:

- target module, widget tree location, or service
- target API endpoint or Socket.io event
- confirmed business rules or success criteria
- downstream dependencies (services, repositories, Socket.io)
- explicit out-of-scope boundaries

---

## Pre-Implementation Structure Checklist

Before writing code, resolve the following:

```
[ ] Widget tree location is confirmed.
    Which screen/page will contain the new feature?
    Which existing widgets are reused?

[ ] State management is assigned.
    Which pattern is used? (BLoC/Provider/Riverpod/GetX)
    Where is the state class placed?

[ ] Service/Repository layer is assigned.
    Where is the business logic?
    Where are the data access methods?

[ ] Socket.io events are specified.
    Event names, payloads, emit/on structure.

[ ] API endpoints are defined.
    Method, path, request/response shape.

[ ] Database changes are planned (if applicable).
    New tables, columns, or migrations in chat-sql/

[ ] Notification requirements are confirmed.
    Local notifications? Push? Triggers?

[ ] Out-of-scope constraints are listed.
```

---

## Background

[Describe the business or technical background.]

[Explain why this implementation is needed now.]

[Specify target module, widget, service, API endpoint.]

---

## Input References

Please use the following inputs:

- `projects/chat/CLAUDE.md`
- `domains/flutter/coding-guide.md`
- `shared/guides/phase-gates.md`
- [requirements document or design output]
- [API contract / Socket.io event definition / database schema]
- [existing widget, service, or repository for reference]

---

## Task Expectations

### 1. Analyze implementation boundary before coding

Understand the feature objective, triggering entry point, participating layers, request/response flow.

Clarify:
- Widget tree entry point
- State management integration point
- Service/Repository call chain
- Socket.io event handling
- API endpoint or local-only behavior

### 2. Implement code following existing patterns

Generate or update the necessary code in the correct layers:
- **UI**: Widgets, screens, animations (`lottie`)
- **State**: BLoC/Provider/Riverpod classes
- **Service**: Business logic, Socket.io client methods
- **Repository**: Data access, local storage, API calls
- **Models**: Dart data classes

Keep responsibilities in the correct layer. Do not mix business logic into UI widgets.

### 3. Implement integrations conservatively

If the feature requires external calls or Socket.io events:
- Follow existing repository patterns
- Use `socket_io_client` for real-time features
- Use `http` for REST API calls
- Handle connection errors gracefully
- Separate local and remote data sources

### 4. Verify the implementation

Where practical:
- `flutter analyze` for the edited files
- `flutter test` for the affected module
- Manual smoke test of the UI
- Socket.io connection test

### 5. Keep the implementation scoped and auditable

Implement only the logic required for the confirmed scenario.

---

## Output Requirements

### A. Implementation summary

[Summarize what was implemented, which module was touched, and how the feature is organized.]

### B. Structure and key classes

[Show the widget tree, package structure, and key class or file names.]

### C. Orchestration and design decisions

[Explain the main call flow, state management, Socket.io integration, and where each responsibility is implemented.]

### D. Verification performed

[List compile checks, tests, or validation steps.]

### E. Assumptions and unresolved gaps

[List any unclear requirements or missing contract details.]

---

## Constraints

- Strictly follow existing code patterns in the repository
- Do not invent new architecture patterns
- Prefer consistency with existing widgets and services
- If something is unclear, make the most conservative choice
- Do not mix business logic into UI widgets
- Do not place API calls directly in widgets — use Service/Repository layers
- Do not add `print()` statements to production code
- Use `flutter_local_notifications` for user-facing notifications
- Reuse existing animations/lottie files when possible
- Handle Socket.io disconnections gracefully
- Preserve existing UI behavior unless the task explicitly requires changes

---

## Success Criteria

The task is successful only if:

1. The implementation is placed in the correct module and follows existing patterns.
2. Responsibilities are correctly distributed across UI/State/Service/Repository.
3. The generated code matches the confirmed requirements without inventing missing details.
4. Verification is performed (`flutter analyze`, `flutter test`).
5. The implementation remains scoped and consistent with existing code.

---

## Optional Implement Task Hints

- prioritize correct widget tree and state management over over-engineering
- use requirements documents and API contracts to constrain implementation
- keep scope tight and avoid implementing unconfirmed features
- call out requirement gaps explicitly
- when adding new files, mirror naming from the closest existing module
- test real-time scenarios (connection drops, rapid messages) in validation
