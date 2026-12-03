# Phase Gate Checklists

Each gate must be explicitly confirmed by the engineer before the workflow proceeds. Display the relevant checklist and wait for confirmation.

Explicit confirmation means a direct gate decision like `Gate 1 approved` or `confirm Gate 2`. A general request like "implement this feature" or "continue" is NOT gate approval.

---

## Gate 0: Session Tool Health Check

Before any AI tool that performs external operations (git, API calls, file writes):

```
[ ] List the session's callable tools and confirm each required tool appears
[ ] If a required tool is absent, report the gap to the engineer and wait
[ ] If a tool is banned by session policy, note exactly which tool is banned
```

---

## Gate 1: Requirements → Implement Plan

Before reading the implement template or generating code:

```
[ ] All open questions in the requirements document are resolved
    No remaining "TBD", "needs confirmation", or "assumed" items touching
    API fields, DB schema, or business rules

[ ] Business facts are confirmed by the engineer (not inferred by AI)
    Includes: field names, enum values, feature flags, notification settings,
    permission model

[ ] API contract is defined:
    - HTTP method and path
    - All required request fields with types
    - Response shape for success case
    - Error HTTP codes and conditions

[ ] Socket.io events are defined (if applicable):
    - Event names and payloads
    - Emit/on structure
    - Room/namespace requirements

[ ] Database operation is defined (if applicable):
    - Target tables
    - SQL intent (INSERT/UPDATE/SELECT/DELETE)
    - Whether new columns or tables are needed

[ ] Target module is confirmed:
    - Module name and package path
    - Widget tree location
    - Service/Repository placement

[ ] Scope boundaries are explicit:
    - What is in scope for this phase
    - What is explicitly deferred
```

**Blocking items**: any unchecked item is a blocker. Do not proceed.

---

## Gate 2: Implement Plan → Code Generation

Before writing any code:

```
[ ] Class names and layer assignments are unambiguous
    No room for AI to invent structure. Every class has a clear
    package path and responsibility (UI/BLoC/Service/Repository)

[ ] All business rules are precisely stated
    Includes: validation logic, sorting/filtering rules, notification triggers

[ ] Call chain is specified end-to-end
    Widget → BLoC/Provider → Service → Repository/Socket.io

[ ] Socket.io events and state updates are specified
    Client-server event mapping, room joins, state sync strategy

[ ] Security, environment, and configuration choices are confirmed
    Includes auth token handling, token refresh, env-specific config

[ ] Architecture movements are confirmed
    Moving files between layers, changing package ownership

[ ] Out-of-scope constraints are listed
    What AI must NOT add, change, or reuse
```

**Blocking items**: any unchecked item is a blocker.

---

## Gate 3: Code Review → Validate

After AI generates or modifies code, the engineer must review before validation:

```
[ ] Engineer reviewed the generated or modified code diff
    The engineer has inspected the key files, not only the AI summary

[ ] Code compiles without errors
    Run: flutter analyze

[ ] Business rules are correct on engineer review
    Engineer has read the key logic paths

[ ] No obvious scope violations
    No extra widgets, endpoints, or dependencies outside the implement spec

[ ] No placeholder code remaining
    No TODO comments representing missing logic
    No throw UnimplementedError() standing in for real code

[ ] Generated-code hygiene is clean
    No low-value comments, redundant documentation
    No debug prints left in production code
```

**Blocking items**: any unchecked item is a blocker.

---

## Gate 4: Validate → Engineer Acceptance

```
[ ] Validation conclusion is PASS
    No blocking findings in the validate report

[ ] All non-blocking observations reviewed
    Engineer has read each non-blocking item

[ ] Pre-acceptance checklist (engineering):
    [ ] flutter analyze passes
    [ ] flutter test passes
    [ ] Critical configuration is present
    [ ] Logging is sufficient for troubleshooting
    [ ] No debug prints in production code

[ ] Pre-acceptance checklist (business):
    [ ] Feature satisfies the confirmed requirements
    [ ] Main chat flow works correctly
    [ ] Error branches return appropriate responses
    [ ] Real-time sync works as expected

[ ] Release considerations noted:
    [ ] Is a canary release or feature flag needed?
    [ ] Are there data migration risks?
```

---

## Skipping a Gate

Gates may only be skipped at the engineer's explicit request. If the engineer says "skip" or "just proceed", acknowledge it and note the skip.

Do not silently skip gates — always make the gate visible before passing through it.
