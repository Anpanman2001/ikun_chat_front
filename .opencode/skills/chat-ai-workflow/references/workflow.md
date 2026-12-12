# Chat AI Workflow

This document defines the standard workflow for **using AI to collaboratively complete feature development** in the Chat project.

## One-Line Principle

> **AI produces output. Engineers make judgments.**

- AI handles: requirement organization, draft proposals, code generation, validation
- Engineers handle: business logic confirmation, key decisions, risk management, final acceptance

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.x, Dart 3.9, `flutter_chat_ui`, Socket.io client |
| Backend | Node.js, Express, Socket.io |
| Database | MySQL |
| State | `shared_preferences`, Socket.io real-time |

## Standard Steps After Receiving a Requirement

```
requirements_* → Gate 1 → implement_* → Gate 2 → code generation → Gate 3 → validate_* → Gate 4
```

### Phase 0: Triage

Determine which category the requirement belongs to:
- **A. Directly implementable**: Clear, bounded incremental change → go to `implement_*`
- **B. Design-first**: API, DB, module boundaries unclear → go to `requirements_*`
- **C. Validation-first**: Existing draft, need to verify → go to `validate_*`

### Phase 1: Requirements (`requirements_*`)

Template: `shared/templates/requirements_task_template.md`

AI produces:
- Requirement scope and boundaries
- API contract draft (endpoints, request/response)
- Database schema suggestions
- Module/package structure
- Architecture and quality constraints
- Risks and open questions

Engineer confirms:
- Business objectives and scope
- API contracts
- Database changes
- Target module and package structure

### Phase 2: Implementation Plan (`implement_*`)

Template: `shared/templates/implement_task_template.md`

The implement document must make explicit:
- Target module and package path
- API endpoint definitions
- Dart class names and layer assignments
- Socket.io event contracts
- Database table changes
- Layer responsibility (UI → BLoC/Provider → Service → Repository)
- Out-of-scope items

### Phase 3: Code Generation

AI generates or modifies code based on the implement document.

Engineer reviews generated code (Gate 3) before validation.

### Phase 4: Validation (`validate_*`)

Template: `shared/templates/validate_task_template.md`

Key checks:
- Code compiles without errors (`flutter analyze`)
- Tests pass (`flutter test`)
- API endpoints respond correctly
- Socket.io events work as expected
- No scope violations

### Gate 4: Engineer Acceptance

Final acceptance that cannot be delegated to AI:
- Business logic correctness
- Main flow and error branches
- Compilation and test results
- Configuration completeness
- Logging sufficiency

## Human-AI Division

| Work Item | AI Suitability | Engineer Must Lead |
|-----------|---------------|-------------------|
| Requirement organization | High | Yes |
| API design draft | High | Yes |
| Database schema draft | High | Yes |
| UI widget code | Very high | No |
| Service/logic code | Very high | No |
| Test code | Very high | No |
| Business rule correctness | Medium | **Must** |
| Architecture decisions | Medium | **Must** |
| Compatibility & release | Low | **Must** |

## Recommended Flows

**Simple feature** (e.g., add a chat filter):
```
Requirements confirmation → implement_* → Engineer confirms → AI codes → Engineer reviews → validate_* → Acceptance
```

**Medium feature** (e.g., new chat room type):
```
requirements_* → Gate 1 → implement_* → Gate 2 → AI codes → Gate 3 → validate_* → Gate 4 → Acceptance
```

**Complex feature** (e.g., real-time translation):
```
requirements_* → validate_*_design → Gate 1 → implement_* → Gate 2 → AI codes → Gate 3 → validate_* → Gate 4 → Acceptance
```

## A Minimal Actionable SOP

```
1. Engineer organizes requirement key facts
2. For complex requirements, use requirements_* to let AI produce a proposal
3. Engineer confirms requirements, boundaries, and key decisions
4. Use implement_* to let AI produce an implementation task document
5. Engineer confirms the implement document
6. Let AI generate or modify code and self-check
7. Engineer reviews the generated or modified code
8. Use validate_* for compliance and completeness validation
9. Engineer completes final acceptance
```

## How to Use the Three Task Templates

- `requirements_task_template.md`: Use when scope, API, DB design is unclear
- `implement_task_template.md`: Use when requirements are confirmed, ready for code
- `validate_task_template.md`: Use to verify a document or code change is compliant

See `shared/templates/` for the blank templates and `shared/examples/` for completed examples.

## Relationship with Repository Conventions

This workflow works with:
- `projects/chat/CLAUDE.md`: Defines AI working mode and project rules
- `domains/flutter/coding-guide.md`: Coding conventions, widget patterns, state management rules
- `.ai/tasks/*.md`: Individual task documents

When conflicts arise:
1. System and hard rules
2. `domains/flutter/coding-guide.md`
3. Individual task documents
4. This workflow document

## Current Conclusion

For the Chat project, the recommended default mode is:
- Simple features: go directly to `implement_*`
- Medium complexity: start with `requirements_*`, then `implement_*`
- When uncertain: insert `validate_*`
- Final business sign-off is always the engineer's responsibility
