# OIDC Authorization Code + PKCE — Raw Flow Reference

This documents the exact HTTP requests and cryptographic operations in an
OIDC Authorization Code flow with PKCE, as implemented against our local
Keycloak instance.

## 1. PKCE Challenge Generation

```typescript
// RFC 7636 §4.1 — code_verifier: 43-128 chars, unreserved URI characters
const codeVerifier = crypto.randomBytes(32).toString('base64url');

// RFC 7636 §4.2 — code_challenge: BASE64URL(SHA256(code_verifier))
const codeChallenge = crypto
  .createHash('sha256')
  .update(codeVerifier)
  .digest('base64url');
```

**Why PKCE exists:** Without PKCE, an attacker who intercepts the authorization
code (e.g., via a malicious browser extension or redirect hijack) can exchange
it for tokens. PKCE binds the code to the original requester's secret.

## 2. Authorization Request

```
GET https://auth.localhost:8443/realms/enterprise-realm/protocol/openid-connect/auth
  ?client_id=editor-client
  &response_type=code
  &redirect_uri=https://online-text-editor.localhost:3000/api/auth/callback/keycloak
  &scope=openid email profile
  &state=<random-csrf-token>
  &nonce=<random-replay-token>
  &code_challenge=<code_challenge>
  &code_challenge_method=S256
```

| Parameter | Purpose | Attack Prevented |
| :--- | :--- | :--- |
| `state` | CSRF protection — verified on callback | Cross-Site Request Forgery |
| `nonce` | Replay protection — embedded in ID token | Token replay/injection |
| `code_challenge` | PKCE — proves code requester == code exchanger | Authorization code interception |

## 3. Token Exchange (Server-Side)

```typescript
// POST to token endpoint — this MUST happen server-side (Route Handler)
const tokenResponse = await fetch(
  'https://auth.localhost:8443/realms/enterprise-realm/protocol/openid-connect/token',
  {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'authorization_code',
      client_id: 'editor-client',
      client_secret: process.env.KEYCLOAK_SECRET!,
      code: authorizationCode,
      redirect_uri: 'https://online-text-editor.localhost:3000/api/auth/callback/keycloak',
      code_verifier: codeVerifier, // PKCE proof
    }),
  }
);
```

## 4. JWT Verification with `jose`

```typescript
import { createRemoteJWKSet, jwtVerify } from 'jose';

const JWKS = createRemoteJWKSet(
  new URL('https://auth.localhost:8443/realms/enterprise-realm/protocol/openid-connect/certs')
);

const { payload } = await jwtVerify(idToken, JWKS, {
  issuer: 'https://auth.localhost:8443/realms/enterprise-realm',
  audience: 'editor-client',
});

// Verify nonce matches what we stored before redirect
if (payload.nonce !== storedNonce) {
  throw new Error('Nonce mismatch — possible token injection');
}
```

## 5. Session Cookie (Encrypted, HTTP-Only)

```typescript
// Encrypt the session payload with AES-256-GCM
const key = await crypto.subtle.importKey(
  'raw',
  Buffer.from(process.env.SESSION_SECRET!, 'base64'),
  'AES-GCM',
  false,
  ['encrypt', 'decrypt']
);

const iv = crypto.getRandomValues(new Uint8Array(12));
const encrypted = await crypto.subtle.encrypt(
  { name: 'AES-GCM', iv },
  key,
  new TextEncoder().encode(JSON.stringify(sessionData))
);

// Set as HTTP-only cookie
cookies().set('session', serializeCookie(iv, encrypted), {
  httpOnly: true,
  secure: true,
  sameSite: 'lax',
  path: '/',
  maxAge: 1800, // 30 minutes
});
```

**Why encrypt the cookie?** A signed-only cookie lets anyone read the claims
(email, roles, sub). Encryption ensures the payload is opaque to the browser
and any client-side JavaScript.
