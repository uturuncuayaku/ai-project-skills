---
name: nist-800-171-web-security
description: >-
  NIST SP 800-171 Rev. 3 security checklist for web apps (TS/Next.js, C++,
  Node, Go, Python). Use for auth, sessions, APIs, RBAC, DB queries, uploads,
  TLS, audit logs, and Compose.
---

# NIST SP 800-171 Rev. 3 — Web Engineering Security Skill

Apply these practical, code-level guardrails aligned with **NIST SP 800-171 Rev. 3** (17 control families, 97 requirements) whenever building or reviewing web applications.

> *Reminder:* Following these controls supports compliance alignment and strong engineering hygiene; it is **not** a substitute for formal compliance assessment, organizational policies, or physical controls.

---

## 1. Pre-Change Check (Before Writing Code)

1. Identify which control families the change touches (`AC`, `IA`, `AU`, `SC`, `SI`, `CM`, `MA`/`SR`, `PL`, `CA`).
2. Confirm explicit **Organization-Defined Parameters (ODPs)** when applicable (session TTL, PKCE TTL, upload size limit, presigned URL TTL, outbound timeout, audit retention).
3. Keep the change scoped—enforce real server-side controls, never security theater.

---

## 2. Core Web Control Checklist

### IA — Identification & Authentication *(also SP 800-63B)*
- Use standards-based **OIDC + OAuth 2.0 Authorization Code + PKCE (`S256`)** via a dedicated IdP (e.g., Keycloak) whenever possible; avoid rolling custom password storage in app code.
- Validate **`state`** (CSRF), **`nonce`** (ID token binding), and **one-time replay consumption** (DB-backed unique hash or atomic server store) before minting a session.
- Verify asymmetric JWT signatures (**`RS256`/`EdDSA`** via JWKS), `iss`, `aud`, and `exp`.
- Require **`email_verified === true`** before linking an IdP identity (`sub`) to an existing local email account; use atomic null-slot updates to avoid linking races.
- Implement **RP-initiated SSO logout** (clearing both app session and IdP SSO session) when the user signs out.
- **800-63B rules:** Prefer phishing-resistant MFA (WebAuthn/FIDO2), favor password **length** over arbitrary composition rules, enforce brute-force rate limiting, and pair absolute session TTLs with idle re-auth timeouts.

### AC — Access Control
- Enforce **RBAC and ownership checks on the server** for every mutation, read of private data, and upload/download URL issuance—fail closed (`401` unauthenticated, `403` unauthorized).
- Scope IdP roles strictly to the current app's client (`resource_access[clientId].roles`), never assuming a role name from another client grants privileges.
- Remove or disable demo persona switchers and bypass routes outside local learning/dev modes.

### SC — System & Communications Protection *(also SP 800-52 Rev. 2)*
- Store sessions in **encrypted, host-only cookies** (`__Host-` prefix, `HttpOnly`, `SameSite=Lax` or `Strict`, `Secure`, `Path=/`, **no** `Domain` attribute). Keep raw tokens and PII out of `localStorage`/`sessionStorage`.
- Use **constant-time comparison** (`timingSafeEqual` / equivalent) for HMACs, digests, and secret tokens.
- Bound all outbound HTTP calls (e.g., IdP token exchange) with explicit timeouts (e.g., `5s`) and never expose raw provider stack traces to callers.
- **800-52 Rev. 2 rules:** Enforce **TLS 1.3** (local dev via `mkcert`), reject TLS 1.0/1.1 and weak ciphers, send HSTS when HTTPS is active, and keep DB/internal admin ports off public interfaces.

### SI — System & Information Integrity
- Use **parameterized SQL** / ORM queries strictly—never concatenate untrusted input into SQL or shell commands.
- Validate and sanitize object storage keys (scoped prefix, reject `..` traversal), MIME types, and byte-size limits; record and verify **SHA-256** digests.
- Add standard security HTTP headers (`Content-Security-Policy`, `X-Content-Type-Options: nosniff`, `Strict-Transport-Security` when HTTPS is active).
- Escape untrusted text before rendering into HTML templates (especially in C++ or vanilla HTML templates where auto-escaping does not exist).

### AU — Audit & Accountability
- Log security-relevant events in a structured, append-only store (`AuditEvent` table or structured JSON log): login success/failure, logout, replay/tamper rejection, permission/share changes, document deletions, and asset downloads.
- Never log secrets, passwords, raw JWTs, session cookies, or unredacted PII.

### CM, MA & SR — Configuration, Maintenance & Supply Chain
- Keep infrastructure declarative in version control (`docker-compose.yml`, realm exports, config files).
- **Never use archived or unmaintained dependencies/images** (e.g., replace archived MinIO CE with **Garage** or **SeaweedFS**).
- Prefer minimal, well-maintained dependencies and lock exact versions (`package-lock.json`, pinned Docker image tags rather than `:latest`).
- Keep dev-only auto-seed/init routines idempotent (`upsert`, catching `P2002` safely).

### CA & PL — Assessment, Monitoring & Planning *(also SP 800-218 SSDF)*
- Write automated negative security tests covering: missing/invalid session (`401`), unauthorized role (`403`), replayed callback (`401`), `nonce`/`state` mismatch, unverified email linking conflict, and tampered tokens/digests.
- **SSDF (800-218) habits:** Keep secrets out of Git, fix root causes (not symptoms) when vulnerabilities or race conditions appear, and record lessons learned + ODPs in the project's requirements doc and SDLC log.

---

## 3. Output Expectations When Completing Web Work

Whenever finishing a meaningful web feature, briefly note in the summary:
1. Which **NIST 800-171 Rev. 3 families** were addressed (e.g., `IA`, `AC`, `SC`).
2. Any **known gap left open** (e.g., HTTP dev mode pending `mkcert` TLS 1.3, `AuditEvent` logging not yet wired, raw HTML escaping pending).
3. Verification performed (type-check, compiler warnings `-Wall -Wextra`, and security test results).
