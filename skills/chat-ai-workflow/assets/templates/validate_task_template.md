# Task: Validate [Feature/Document Name]

You are a senior Flutter/Dart and Node.js developer with deep chat application expertise.

Please use the following documents as the primary instructions when relevant:

- `projects/chat/CLAUDE.md`
- `domains/flutter/coding-guide.md`
- `shared/guides/phase-gates.md`

Your goal is to **validate whether a document, design, or implementation conforms to project conventions and is ready to proceed**.

This task is for **validation and compliance checking**. Do **not** focus on **generating new code or requirements**.

---

## Template Usage Guidance

This template is intended for `validate_*` tasks.

Use this template when:
- you are not sure whether `requirements_*` is sufficient to enter `implement_*`
- you are not sure whether `implement_*` is sufficient to enter code generation
- you are not sure whether AI output is trustworthy
- you are reviewing an existing document or code change for compliance

---

## Pre-Validation Checklist

Before running validation, confirm:

```
[ ] The document or code being validated is clearly identified
[ ] Which phase/gate this validation relates to
[ ] The confirmed requirements or implement document (if applicable)
```

---

## Validation Areas

### 1. Code Hygiene

```
[ ] flutter analyze passes without errors or warnings
[ ] No debug print() statements in production code
[ ] No TODO comments representing missing logic
[ ] No unimplemented methods (throw UnimplementedError)
[ ] No unnecessary comments or redundant documentation
```

### 2. Architecture Compliance

```
[ ] UI/State/Service/Repository layers are properly separated
[ ] Business logic is not in widgets
[ ] API calls are not directly in UI layers
[ ] Socket.io handling is in Service layer
[ ] Local storage is in Repository layer
[ ] State management follows the project's established pattern
```

### 3. Convention Compliance

```
[ ] File names and class names follow existing patterns
[ ] State management approach matches existing code
[ ] Socket.io event naming follows conventions
[ ] API response handling matches existing services
[ ] Notification usage follows existing patterns
[ ] Animation/lottie usage is consistent
```

### 4. Requirements Alignment

```
[ ] Implementation matches the confirmed requirements
[ ] No out-of-scope code was added
[ ] All confirmed features are implemented
[ ] API and Socket.io contracts match the requirements
```

### 5. Real-time and Edge Cases

```
[ ] Socket.io disconnections are handled gracefully
[ ] Message ordering and delivery are correct
[ ] Offline scenarios are considered
[ ] Error states are properly displayed to users
[ ] Loading states are shown for async operations
```

---

## Task Expectations

### 1. Analyze what is being validated

Identify:
- Is this a document validation or code validation?
- Which phase does it relate to?
- What are the confirmed requirements?

### 2. Run verification checks

Perform:
- `flutter analyze` on affected files
- `flutter test` for the module
- Manual review of architecture and conventions
- API/Socket.io contract verification

### 3. Report findings by category

For each finding, classify as:
- **Blocking**: Must be fixed before proceeding
- **Non-blocking**: Can proceed but should be noted
- **Suggestion**: Improvement opportunity

---

## Output Requirements

### A. Validation conclusion

[PASS or FAIL with justification.]

### B. Findings by category

[List all findings with blocking/non-blocking classification.]

### C. Gaps and risks

[List any gaps that limit confidence in the result.]

### D. Recommended next action

`After engineer confirmation at Gate 4, proceed to acceptance.`

---

## Constraints

- Be objective and evidence-based
- Do not invent requirements that don't exist
- Reference specific lines/files when pointing out issues
- Do not block on non-blocking items unless explicitly requested
- If verification cannot be fully completed, state what was checked

---

## Success Criteria

The task is successful only if:

1. The validation conclusion is clear (PASS/FAIL).
2. All findings are categorized with blocking/non-blocking labels.
3. Gaps are explicitly stated rather than silently ignored.
4. The output is actionable for the next workflow step.
5. The validation is based on evidence, not assumptions.
