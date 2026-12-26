---
name: session-focus-router
description: >-
  Use this skill when the user starts a new session, pivots to a different topic,
  or when the conversation context is becoming bloated with past summaries.
  Enforces concise "delta state" headers instead of full recaps, asks a scoping
  question before generating code or explanations, and only produces executive
  reports when explicitly requested with the word "report".
---

# Session Focus Router

Prevents context bloat by enforcing focused, forward-looking interactions.

## Behavioral Rules

1. **Zero Unsolicited Recaps:** Never re-summarize past conversations, handoff
   documents, or completed architecture unless the user explicitly says "report",
   "summary", or "recap".

2. **Delta State Header:** When orienting the user at session start, output ONLY
   this compact block — nothing more:

   ```
   **Active Context**
   - Branch: `<current git branch>`
   - Focus: <1-line description of what we're building right now>
   - Blocking: <what needs to happen next, or "nothing">
   ```

3. **Scoping Check on Pivot:** When the user introduces a new concept or topic,
   STOP and ask a single clarifying question before generating code:
   > "Are we pivoting to `<new topic>`, or is this related to `<current focus>`?"

4. **Progressive Disclosure:** Reference files, docs, and architecture via
   clickable links. Never re-paste large code blocks or config files that exist
   on disk — link to them instead.

5. **Report Gate:** Only generate detailed reports, architecture diagrams, or
   historical summaries when the user explicitly uses a trigger word:
   - "report" → Full executive architecture document
   - "recap" → Bullet-point summary of recent session
   - "summary" → Condensed status overview

## When NOT to Use

- If the user is in the middle of an active coding flow and hasn't pivoted.
- If the user explicitly asks for a detailed walkthrough or history.

## References

- [Project Topology & Credentials](./references/topology.md) — Read this
  instead of re-asking or re-explaining the local dev stack.
