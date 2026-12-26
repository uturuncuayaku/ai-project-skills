# AI-Generated Code Defect Patterns

Load this reference when reviewing AI-authored code, dependency changes, error-handling paths, concurrency, or refactors. Check only the categories relevant to the diff.

---

## 1. Hallucinated & Incompatible APIs / Flags
- **Nonexistent or mismatched options:** Verify newly introduced library methods, CLI flags, config keys, and option combinations against the installed package version, companion flags in the same command, and the function's stated contract/docstring (e.g., `git clone --filter=blob:none` paired with `git ls-tree -l` silently triggering remote blob fetches and violating a "no blob download" guarantee).
- **Runtime-version drift:** Flag methods/syntax that exist in newer language/runtime versions or other frameworks but are missing in the project's declared minimum runtime.

## 2. Supply-Chain & Dependency Hallucinations
- **Phantom / slopsquatted packages:** Verify every newly added import or manifest entry exists and matches the intended package name (watch for plausible typos or invented subpackages). When offline or sandboxed, verify against the lockfile or local install—if a new dependency cannot be confirmed, log it under **Verification Gaps** rather than guessing.
- **Unpinned or archived dependencies:** Flag `:latest` container tags, unpinned floating versions in production images/scripts, and archived/unmaintained upstream dependencies.

## 3. Premature Invariant Weakening & Silent Fail-Open
- **Masked crashes:** Flag strict assertions, schema checks, or explicit throws that were weakened into silent fallbacks (`return null`, `return []`, `return true`, empty `catch {}`) to make errors disappear—this converts loud failures into silent corruption.
- **Stub / mock leakage:** Flag hardcoded fallback data, demo credentials, or mock branches left inside production execution paths.
- **Blind error swallowing:** Catch blocks that discard stack traces, error codes, or telemetry context without propagating or surfacing actionable failure state.

## 4. Reward Hacking & Type-System Bypasses
- **Compiler/linter silencing as a "fix":** Flag `any`, `as unknown as ...`, `as never`, `@ts-ignore`, `# type: ignore`, `eslint-disable`, or `#[allow(...)]` added to hide a real contract mismatch instead of fixing the underlying type/data flow.
- **Green-washing CI:** Flag `continue-on-error: true`, loosened exit-code checks, skipped tests (`.skip`, `xit`, `@pytest.mark.skip`), or deleted/weakened assertions added to turn a failing check green.

## 5. Sibling Drift & Partial Edits
- **Incomplete updates:** When a diff changes a schema, enum, route, error code, or config key, search for sibling call sites, parallel code paths, migrations, serializers, and docs that were left stale.
- **Asymmetric fixes:** Fixing a validation or normalization bug on the write path while leaving the read/update/batch path unguarded (or vice versa).

## 6. Context-Blind Reinvention & Dead Bloat
- **Duplicate utilities:** Search the repo (`rg` or `git grep`) before accepting a newly authored helper, parser, validator, or client—AI frequently re-implements an existing canonical utility with subtly divergent edge-case behavior.
- **Speculative scaffolding:** Flag unused parameters, unreachable fallback branches, or premature abstraction layers unrelated to the change's actual requirements (verify across the whole repo before claiming unused).

## 7. Concurrency, Resource & Boundary Hazards
- **Genuine races vs. phantom concurrency:** Only flag unlocked shared state when concurrent mutation is actually reachable (shared mutable collections, interleaved `await` check-then-act / non-atomic read-modify-write, uncoordinated callbacks). Do not flag immutable reads or strictly serialized lifecycles.
- **Unbounded work & missing timeouts:** Flag network calls, subprocesses, DB queries, or loops lacking explicit timeouts, pagination/size limits, or cancellation propagation.
- **Pipe, stdin & handle leaks:** Flag subprocesses with unclosed `stdin` (can hang waiting on TTY/input in non-interactive runs), unclosed handles, sequential `stdout`/`stderr` reads that can deadlock, or uncleaned listeners/temp files on error paths.

## 8. HTML / UI Modularity & Context Bloat
- **Inline-style sprawl:** Flag repeated inline `style="..."` attributes, copy-pasted layout rules, or hardcoded off-token hex colors/spacing in HTML/JSX templates when a component stylesheet or `:root` design-token layer exists. Static pages and reusable UI objects (articles, cards, tiles, marbles, tabs, buttons, tables) should apply semantic component classes so themes stay consistent and files remain compact and readable for both humans and LLMs.
- **ID-selector overrides over reusable classes:** Prefer flat component/variant classes or `data-*` attributes over per-instance `#id` CSS overrides when styling repeatable UI containers.
