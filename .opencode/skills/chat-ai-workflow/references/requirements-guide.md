# Requirements Conversation Guide

This guide helps the AI conduct a multi-round requirements conversation during Phase 1.

## Opening

When starting a requirements conversation:

1. Confirm the engineer's intent and the target feature
2. Ask about the business objective: "What problem does this feature solve?"
3. Identify the consumers: "Who will use this? (e.g., chat users, group admins)"

## Key Question Areas for Chat Features

### Core Functionality
- What is the primary user action? (send message, join room, react, etc.)
- What triggers the feature? (button tap, socket event, timer)
- What are the success and failure paths?

### Real-time Behavior
- Does this feature require real-time sync? (Socket.io)
- Which rooms or channels are affected?
- What happens if the connection drops mid-operation?

### State Management
- What app state changes? (messages, rooms, user status)
- Does it use BLoC, Provider, Riverpod, or GetX?
- What state persists locally? (`shared_preferences`)

### UI/UX
- Which existing widgets are reused? (`flutter_chat_ui`)
- What new widgets are needed?
- Are there animation or transition requirements? (`lottie`)

### Notifications
- Does this feature need local notifications? (`flutter_local_notifications`)
- What triggers them?

### Offline Support
- Does the feature work offline?
- What data is cached locally?

## Handling Ambiguity

When requirements are vague:

1. **Don't invent facts**. State assumptions explicitly.
2. Ask one question at a time to avoid overwhelming the engineer.
3. List all unclear points at the end as "Open Questions".
4. Suggest the most conservative approach for each gap.

## Closing the Requirements Round

Before moving to Gate 1, confirm:

- Business objective is stated clearly
- Scope boundaries are defined (in-scope vs. out-of-scope)
- API endpoints and Socket.io events are specified
- Database changes are documented
- All open questions are listed

## Example Prompt Structure

```
Feature: [name]
Business objective: [what problem this solves]
Target users: [who uses it]
In scope: [what's included]
Out of scope: [what's deferred]
Key constraints: [technical, timeline, compatibility]
```

## Principle

> **Business facts must not be invented by AI.**

If a fact is uncertain, state it as an assumption and flag it for the engineer.
