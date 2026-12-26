---
name: ts-file-headers
description: >-
  Standardized JSDoc file header and comment discipline for new or documented
  TypeScript modules and tests.
---

# TypeScript File Headers & Comment Discipline

Every TypeScript (`.ts` / `.tsx`) source and test file must begin with a standardized JSDoc file header before its imports.

## 1. Required File Header Format

```ts
/**
 * @file <repo-relative-path>
 * @description <One-line summary of the module's responsibility and boundaries.>
 * @author Antigravity (<Human-Readable Model Name>)
 * @skills <comma-separated skill names used, or "none">
 * @date YYYY-MM-DD
 */
```

### Rules
- **`@file`:** Use the exact repository-relative path (e.g., `src/lib/session-cookie.ts`).
- **`@description`:** State *what* the module owns and *what* boundary it enforces (no vague "helper functions" filler).
- **`@author`:** Always attribute `Antigravity` with the human-readable model name in parentheses.
- **`@skills`:** List the exact skill names loaded or followed during authoring.
- **`@date`:** Use ISO date `YYYY-MM-DD` matching the local session date.
- **Idempotency:** Do not duplicate headers if an `@author Antigravity` header already exists; update `@description` or `@date` in place when a file's responsibility changes meaningfully.

## 2. Inline Comment Guidelines

- **Comment the *why*, not the *what*:** Explain invariants, security boundaries (e.g., why `__Host-` omits `Domain`, why `parts[4][0]` is mutated instead of base64url padding bits), and foreign-key teardown ordering.
- **Preserve existing documentation:** Keep unrelated docstrings and comments intact during refactors.
