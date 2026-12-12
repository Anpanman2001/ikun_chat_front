---
name: chat-ai-workflow
metadata:
  tier: standard
  scope: project
  side_effects: read-local
  mcp_servers: []
description: |
  The Chat project AI workflow router. Use when the engineer wants AI to manage the
  full feature lifecycle: requirements → implementation plan → code generation →
  validation → acceptance. This skill detects intent, routes to the right phase,
  enforces phase boundaries, and stops at gates. It never runs the phase work itself.
  Trigger when the engineer says "start workflow", "implement this feature",
  "chat-ai-workflow", or describes any backend/frontend task that needs structured
  development with gate checkpoints.
---

# Chat AI Workflow Router

Use this skill to manage the Chat project's AI-assisted development lifecycle.

## How It Works

```
requirements_* → Gate 1 → implement_* → Gate 2 → code → Gate 3 → validate_* → Gate 4 → Acceptance
```

This skill **routes** — it selects the right phase skill and enforces boundaries. It does not do the implementation itself.

## Phase Selection

When the engineer gives a task, determine the correct entry point:

| Engineer Says | Phase | Action |
|--------------|-------|--------|
| "Start a new feature" or vague requirement | `requirements_*` | Run requirements conversation |
| "Implement [specific feature]" with clear scope | `implement_*` | Create implementation plan |
| "Review my code" or "check this" | `validate_*` | Run validation |
| "This is done, check it" | Gate 4 | Final acceptance |

## What to Read First

Before doing anything, read:

1. `projects/chat/CLAUDE.md` — project context and rules
2. `domains/flutter/coding-guide.md` — Flutter conventions
3. `shared/guides/phase-gates.md` — gate checklists
4. `shared/workflows/chat-ai-workflow.md` — full workflow definition

## Gate Enforcement

**Hard rule**: Never cross a phase boundary without the corresponding engineer confirmation.

When you reach a gate:

1. Display the checklist from `shared/guides/phase-gates.md`
2. Wait for explicit engineer confirmation
3. Only proceed after "Gate N approved" or "confirm Gate N"
4. A general "continue" or "just do it" is NOT gate approval

## Key Project Rules

- Frontend: Flutter + Dart, BLoC pattern, `flutter_chat_ui`
- Backend: Node.js + Express + Socket.io
- Database: MySQL
- State management: BLoC pattern
- Socket.io for real-time messaging
- `shared_preferences` for local storage
- `flutter_local_notifications` for notifications

## Read-First, Write-Gated

Steps that only read (code review, validation checks) run freely.
Steps that write external systems (git commits, pushes) pause for confirmation.

## Example Prompts

```
Use chat-ai-workflow. Start workflow for: Add message reactions feature.
```

```
Use chat-ai-workflow. Implement the chat room typing indicator.
```

```
Use chat-ai-workflow. Validate the current changes before PR.
```

## When NOT to Use

- Simple single-line fixes (use direct instruction)
- Non-code tasks (use `chat-ai-workflow-maintainer`)
- Git operations only (use `git-submission` skill)
- PR review comments (use `pr-review-comments` skill)

## Maintenance

To update workflow assets, edit `ai-workflow/shared/` first, then sync to skill directories.
See `ai-workflow/README.md` for the sync process.
