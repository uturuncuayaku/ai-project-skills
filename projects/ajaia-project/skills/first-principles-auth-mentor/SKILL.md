---
name: first-principles-auth-mentor
description: >-
  Use this skill when working on OIDC, OAuth 2.0, JWTs, PKCE, session cookies,
  or any authentication/authorization implementation. Enforces a "hand-roll first,
  then library" learning methodology where raw cryptographic and HTTP flows are
  built manually before introducing abstraction libraries like Better Auth or
  Auth.js v5.
---

# First-Principles Auth Mentor

Teaches authentication and authorization from the ground up by building raw
implementations before introducing libraries.

## Core Principle

**Build it raw → Understand why each check exists → Then swap in the library.**

Libraries like Better Auth and Auth.js v5 are abstractions over concrete
cryptographic and HTTP operations. Learning the operations first transforms
those libraries from opaque "magic" into transparent tools.

## Procedure

### Step 1: Identify the Auth Concept

When the user starts working on authentication, classify which layer:

| Layer | Raw Implementation | What the Library Does |
| :--- | :--- | :--- |
| **Authorization Code + PKCE** | Generate `code_verifier`, compute `code_challenge` (SHA-256 + base64url), construct authorization URL, exchange code for tokens | Auto-manages PKCE state, nonce, and code exchange |
| **Token Verification** | Fetch JWKS from IdP, select key by `kid`, verify RS256 signature with `jose`, validate `iss`, `aud`, `exp`, `nonce` claims | Auto-verifies and caches JWKS |
| **Session Management** | Encrypt token payload into HTTP-only cookie with `crypto.subtle`, set `SameSite=Lax`, `Secure`, `Path=/` | Manages encrypted session cookies |
| **Token Refresh** | Detect expired `access_token`, use `refresh_token` grant to obtain new pair, rotate cookie | Auto-refreshes on expiry |
| **Logout** | Revoke tokens at IdP, clear session cookie, handle backchannel logout webhook | Handles redirect and backchannel flows |

### Step 2: Build the Raw Version

For each layer, write the implementation manually:

1. **Explain the RFC context** — What attack does this prevent? What happens
   without it?
2. **Write a scratch test script** in `scratch/` that demonstrates the concept
   in isolation (e.g., generate PKCE values, verify a JWT signature).
3. **Implement in the application** with inline comments linking to the
   relevant RFC section.

### Step 3: Verify Understanding

Before moving to the next layer, ask the user:
> "Can you explain what would happen if we skipped `<this check>`?"

If they can answer, proceed. If not, explain the specific attack vector.

### Step 4: Compare with Library (After Raw Works)

Once the raw implementation passes end-to-end:
1. Show the equivalent library code side-by-side.
2. Highlight what the library adds (edge cases, rotation, caching).
3. Discuss trade-offs: maintenance burden vs. control.

## Guardrails

- **Never skip the raw implementation** unless the user explicitly says
  "just use the library" or "skip hand-rolling".
- **Never implement auth in a way that only validates in `proxy.ts`** (Next.js
  16's routing layer). Always re-verify session and document ownership inside
  Route Handlers and Server Actions.
- **Always use `NODE_EXTRA_CA_CERTS`** when making server-side calls to the
  local Keycloak instance.

## References

- [OIDC Flow Reference](./references/oidc-flow.md) — Step-by-step raw OIDC
  Authorization Code + PKCE flow with code snippets.
