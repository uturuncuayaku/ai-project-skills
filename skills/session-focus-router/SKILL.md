---
name: session-focus-router
description: >-
  Use this skill when starting a new session, pivoting to a different topic,
  or when the conversation context is becoming bloated with past summaries.
  Enforces concise "delta state" headers instead of full recaps, asks a scoping
  question before generating code or explanations, and only produces executive
  reports when explicitly requested with the word "report".
---

# Session Focus Router

Prevents AI context bloat and conversational drift by enforcing focused, forward-looking interactions.

## Behavioral Rules

1. **Zero Unsolicited Recaps:** Never re-summarize past conversations, handoff
   documents, or completed architecture unless the user explicitly asks with trigger words:
   `"report"`, `"summary"`, or `"recap"`.

2. **Delta State Header:** When orienting at session start or after long turns, output ONLY
   this compact block:

   ```
   **Active Context**
   - Branch: `<current git branch>`
   - Focus: <1-line description of the immediate task>
   - Blocking: <what needs to happen next, or "nothing">
   ```

3. **Scoping Check on Topic Pivots:** When a new concept or task is introduced,
   STOP and ask a single clarifying question before generating code:
   > "Are we pivoting to `<new topic>`, or is this part of `<current focus>`?"

4. **Progressive Disclosure:** Reference files and architecture via clickable links.
   Never dump large code blocks or config files that already exist on disk.

5. **Report Gate:** Reserve long executive reports or architecture diagrams for when
   the user explicitly requests them using the trigger words.
