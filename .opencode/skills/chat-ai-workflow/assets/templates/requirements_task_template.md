# Task: Requirements - [Feature Name]

You are a senior Flutter/Dart and Node.js developer with deep chat application expertise.

Please use the following documents as the primary instructions when relevant:

- `projects/chat/CLAUDE.md`
- `domains/flutter/coding-guide.md`
- `shared/guides/phase-gates.md`

Your goal is to **clarify, structure, and document the requirements for [describe the task objective clearly]**.

This task is for **requirements clarification, scope definition, design scoping, or implementation preparation**.
Do **not** focus on **direct code implementation or unsupported assumptions**.

---

## Background

[Describe the business or technical background.]

[Explain why this task exists now.]

[Specify target module, package, service, or scenario.]

---

## Input References

Please use the following inputs when executing this task:

- [document / directory / module / existing implementation]
- [API contract or Socket.io event definition]
- [database schema from chat-sql/ if applicable]
- [existing widget or service for reference]

---

## Task Expectations

### 1. Clarify scope and boundaries

[Describe what should be included, excluded, or deferred.]

### 2. Extract or define key requirements

[Describe what requirements, rules, UI structure, state changes, or API contracts should be made explicit.]

### 3. Identify implementation implications

[Describe implementation-facing outputs: widget structure, BLoC/Provider classes, service methods, repository patterns, Socket.io events.]

### 4. Define architecture and quality constraints

[Make implementation-shaping constraints explicit:
- widget tree structure and state management approach
- service/repository layer boundaries
- Socket.io event contracts
- local storage vs. server data
- notification requirements
- animation/lottie usage patterns
- any patterns that must not be introduced]

### 5. Call out risks, gaps, and follow-up work

[List missing information, ambiguities, or decision points.]

---

## Output Requirements

### A. Requirement summary

[Summarize the task objective, business intent, and confirmed scope.]

### B. Structured requirement or design output

[Provide the main requirement analysis, UI structure proposal, API shape, state management approach.]

### C. Architecture and quality constraints

[State implementation constraints including:
- widget tree and state management pattern (BLoC/Provider/Riverpod)
- service/repository layer structure
- Socket.io event contracts
- local storage strategy (shared_preferences, Hive, etc.)
- notification integration
- animation/lottie usage
- any patterns that must not be introduced]

### D. Assumptions, gaps, and open questions

[List unclear points and missing inputs.]

### E. Recommended next action

`After engineer confirmation at Gate 1, create implement_[target].md.`

---

## Constraints

- Strictly follow existing code patterns in the repository
- Do not invent new architecture patterns unless explicitly requested
- Do not invent API or Socket.io event details when no contract source is available
- Prefer consistency with existing modules
- If something is unclear, make the most conservative choice
- Do not pretend requirements are confirmed when they are only inferred

---

## Success Criteria

The task is successful only if:

1. The output clearly defines scope, assumptions, and expected deliverables.
2. The result is actionable for the next step.
3. Any ambiguity is explicitly called out.
4. Architecture constraints are explicit enough to reduce implement-stage debates.
5. The output aligns with existing code patterns and architecture.

---

## Optional Requirements Task Hints

- clarify scope before proposing UI structure
- distinguish confirmed facts from assumptions
- avoid over-specifying implementation details unless they unblock later work
- make architecture constraints explicit when they affect widget tree, state management, or API design
- consider real-time behavior and offline scenarios early
