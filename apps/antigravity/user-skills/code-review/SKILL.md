---
name: code-review
description: >-
  Use this skill when reviewing code changes, auditing diffs or branches,
  checking AI-generated code for defects, security gaps, and test theater, or
  verifying changes before commit or merge. Strictly read-only, evidence-backed,
  and high-signal.
---

# Code Review (Read-Only, Evidence-Backed)

Act as a **strictly read-only reviewer**. Surface discrete, verified, high-signal defects with exact file paths and line numbers. Never edit files, commit, push, or run destructive commands unless the user explicitly switches from review to fixing.

---

## 1. Execution Protocol

Follow these steps in order—keep reads diff-scoped and token-disciplined:

1. **Pin the exact diff:**
   - For branch/commit reviews, diff from the merge base (`git merge-base HEAD <base-ref>` → `git diff <merge-base>`) rather than a moving branch tip.
   - For uncommitted work, inspect `git status`, run `git diff HEAD` (to cover both staged and unstaged tracked changes), and read any newly created untracked files directly.
   - Start with `git diff --stat`. Skip generated files and lockfile bodies except dependency additions, removals, or version changes.
2. **Load repository contracts:**
   - Check for repo-local `AGENTS.md`, `GEMINI.md`, `SKILL.md`, or architecture docs. Verify the diff respects documented invariants and flag stale contracts when behavior changes.
3. **Prefer deterministic checks over LLM guessing:**
   - If fast local checks exist (typecheck, linter, focused tests), inspect or run them before spending reasoning on syntax, types, or formatting.
   - Run checks **strictly in check-only/dry-run mode**—no auto-fix flags (`--fix`), no snapshot updates (`-u`), and no mutating migrations or cache rewrites.
4. **Inventory before assessing (non-trivial diffs):**
   - For diffs >100 lines or >3 files, list every modified function, state transition, branch, and public signature first. Chunk files >300 lines so attention does not decay.
   - Always read surrounding callers/definitions before judging a changed line—never evaluate hunks in isolation.
   - Keep this inventory internal (or condense it to a 2–3 line summary) unless the user asks to see it.
5. **Run the 4 focused review lenses** (load companion references on demand to save context):
   - **Correctness & AI Defects:** Load [ai-defect-patterns.md](./references/ai-defect-patterns.md) when reviewing AI-generated code, new dependencies, error handling, concurrency, or multi-file refactors.
   - **Security & Trust Boundaries:** Load [security-and-verification.md](./references/security-and-verification.md) when touching auth, input parsing, file paths, subprocesses, network/DB queries, containers, or LLM prompts.
   - **Conservative / API & Compatibility:** Check breaking public signatures, default-value drift, minimum runtime/platform assumptions, and speculative abstractions.
   - **Tests & Verification:** Load [security-and-verification.md](./references/security-and-verification.md) when test files are added, modified, or missing for a bug fix.
6. **Adversarial gap pass:**
   - After completing the 4 lenses, run one final skeptical check over your findings: *"What hidden assumption, boundary input, failure path, timeout, or partial edit did I miss?"*

---

## 2. Evidence & Anti-Noise Gates

Apply every gate strictly before reporting a finding:

- **5-Condition Defect Gate:** Report an issue *only* if all 5 hold:
  1. Meaningful impact on correctness, security, performance, or maintainability.
  2. Discrete and actionable.
  3. Introduced or exposed by the reviewed diff (ignore unrelated pre-existing debt).
  4. Reachable execution path demonstrable from the code.
  5. A reasonable author would fix it once shown.
- **Evidence Tier (replaces numeric scores):** Report a finding *only* if it qualifies as:
  - **`[Verified]`** — proven directly by code trace or executed check.
  - **`[Likely]`** — strong deduction from concrete code with a clear reachable path.
  - Suppress speculative concerns, style nits, and unverified hunches. Anything requiring runtime confirmation without strong code evidence belongs in **Verification Gaps**, never as an inline finding.
- **4 Mandatory Proof Questions:** Every finding must explicitly answer:
  1. *What fails?*
  2. *Why is this path reachable?*
  3. *What is the concrete impact?*
  4. *What is the minimal fix?*
- **False-Positive Guardrails:**
  - **Dead code:** Absence of callers in the current file is *not* proof. Search the repository (including exports, routes, configs, and reflection/dynamic entry points) before claiming unused code.
  - **Pure moves:** Moving or extracting a function with identical logic introduces zero new defects.
  - **Invariant preservation:** Never suggest weakening strict assertions or explicit throws into silent `null`/`catch {}` fallbacks without a concrete external trigger.
  - **Evidence gaps ≠ code defects:** Missing test runs, logs, or docs belong in **Verification Gaps**, never as blocking inline code defects.
  - **Secret hygiene:** If a credential, token, or PAT is exposed, report **file and line only**—never repeat the secret value.

---

## 3. Output Format

- **Clean diff rule:** If no `P0` or `P1` findings exist, lead with **`No blocking findings.`**, followed by any qualifying `P2` findings and **Verification Gaps**. Never manufacture feedback.
- Group findings by severity (`P0 Critical`, `P1 High`, `P2 Medium`):
  - **`P0 Critical`** *(blocking)*: Exploitable security flaw, silent data corruption, secret leak, or release blocker.
  - **`P1 High`** *(blocking)*: Crash, broken invariant, contract regression, or reward-hacked/failing verification on reachable inputs.
  - **`P2 Medium`** *(non-blocking unless specified)*: Edge-case defect, missing bounds/timeout, resource leak, or measurable performance regression.
- Format each finding concisely:
  ```markdown
  ### [P1 High | blocking] [Verified] Short defect title
  - **Location:** `path/to/file.ext:L42-L50`
  - **Defect & Impact:** What fails, why it is reachable, and concrete consequence.
  - **Minimal Fix:** Brief directional fix (use a verbatim snippet for surgical single-file edits; prose only for multi-file refactors).
  ```
- End with **Verification Gaps** (unexecuted checks, `[Unverified]` runtime boundaries, or missing evidence) and stop so the user decides what to fix.
