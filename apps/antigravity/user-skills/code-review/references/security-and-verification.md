# Security Boundaries & Verification Theater Audit

Load this reference when a diff touches authentication, untrusted input, filesystem/subprocess/network boundaries, containers, LLM prompts, or test files.

---

## 1. Security & Trust Boundaries

### Secret & Sensitive Data Handling
- **Never quote leaked secrets:** If a hardcoded token, API key, PAT, private key, or password appears in code, tests, or configs, report **file and line only**.
- **Log & telemetry redaction:** Flag raw JWTs, session cookies, authorization headers, passwords, or unredacted PII written to logs, error messages, or client responses.

### Authentication, Authorization & Sessions
- **Server-side enforcement:** Every state-changing route, RPC, or server action must verify authentication and resource-level authorization (RBAC/ownership) server-side—never rely on client-side guards or hidden UI.
- **State & token integrity:** Verify `state`/`nonce`/CSRF checks, webhook signature verification (constant-time comparison), replay protection, and secure cookie attributes (`HttpOnly`, `Secure`, `SameSite`, `__Host-` where applicable).
- **Weak randomness & crypto:** Flag `Math.random()` (or non-CSPRNG equivalents) used for tokens, session IDs, or nonces, and weak hashes (MD5/SHA-1) used for passwords.
- **Mass assignment:** Flag raw request bodies or untrusted objects spread directly into DB/ORM writes without an explicit allowlist/schema.

### Injection, Paths, SSRF & Deserialization
- **SQL & queries:** Flag string interpolation or concatenation in queries; require parameterized bindings.
- **Command execution:** Flag shell string interpolation (`sh -c`, `shell=True`, template strings); require explicit argument arrays and timeouts.
- **Path traversal:** Untrusted path segments must be canonicalized and checked to remain inside the intended root directory (reject `..`, null bytes, and symlink escapes).
- **SSRF & open redirects:** Flag server-side fetches of user-supplied URLs without allowlisting or blocking internal/metadata IP ranges (e.g., `169.254.169.254`, RFC 1918 private ranges), and unvalidated redirects after login or OAuth.
- **HTML & serialization:** Flag unescaped HTML sinks (`innerHTML`, `dangerouslySetInnerHTML`, raw template interpolation) and unsafe polymorphic deserialization (`pickle`, `yaml.load` without safe loader, `eval`).

### AI / Agent & Container Boundaries
- **Prompt & tool injection:** Flag untrusted external text (repo files, web scrapes, user inputs, tool outputs) concatenated directly into privileged system prompts or passed unchecked into shell/write tools.
- **Unbounded agent/retry loops:** Require explicit iteration caps, token/size limits, and backoff on retries or autonomous loops.
- **Containers:** Flag root execution, missing read-only rootfs or dropped capabilities where isolation is expected, or secrets baked into image layers/build args.

---

## 2. Test & Verification Theater Audit

Inspect test diffs with the same skepticism as production code:

- **Red-phase proof for bug fixes:** Every bug fix needs a regression test that **fails without the fix and passes with it**. Verify by code trace (or a non-mutating check); if you cannot confirm it would fail without the fix, record it under **Verification Gaps** rather than marking it `[Verified]`.
- **Deleted tests hiding behavior drift:** Flag existing assertions or regression tests deleted alongside a production logic change without a matching spec change—this often masks unintended regressions.
- **Tautological assertions:** Flag assertions that cannot meaningfully fail (asserting non-null on statically non-nullable objects, asserting a constant equals itself, un-awaited async assertions, or only checking `toBeDefined()`/`toBeTruthy()` instead of actual state/output).
- **Mock-only theater:** Flag tests that mock out the core logic under test so only the mock wiring is exercised, hiding real integration or contract breaks.
- **Assertion poisoning:** Watch for AI-generated tests that capture buggy current output verbatim as the expected value—verify expected values against the spec/contract, not the implementation.
- **Boundary coverage:** Verify tests exercise error paths, empty/boundary inputs, and permission failures—not just the happy path.
- **Honest verification gaps:** Clearly list any checks (integration tests, live migrations, cross-platform builds) that could not be run so they are not mistaken for verified coverage.
