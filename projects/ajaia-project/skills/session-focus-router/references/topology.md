# Ajaia Project — Local Dev Topology

> This file is the single source of truth for the local development stack.
> Agents should read this file instead of re-explaining the architecture.

## Domains (RFC 6761 `.localhost`)

| Domain | Port | Service |
| :--- | :--- | :--- |
| `online-text-editor.localhost` | 3000 | Next.js 16 (Turbopack) |
| `auth.localhost` | 8443 | Keycloak 26 (OIDC IdP) |
| `localhost` | 8025 | Mailpit Web UI |

## Docker Compose

- File: `docker-compose.auth.yml`
- Network: `auth-network` (external bridge)
- All ports pinned to `127.0.0.1`

## Certificates (mkcert, clamped SANs)

| Path | SAN | Used By |
| :--- | :--- | :--- |
| `mkcert/app/cert.pem` | `DNS:online-text-editor.localhost` | Next.js `dev:https` |
| `mkcert/auth/cert.pem` | `DNS:auth.localhost` | Keycloak TLS |

- Root CA: `~/.local/share/mkcert/rootCA.pem`
- Firefox: **Clean** — zero custom CAs
- Google Chrome: **Clean** (`~/.pki/nssdb` is clean, zero custom CAs)
- Chromium (Dev): Isolated at `~/.config/chromium-dev/`, trusts `mkcert development CA` in dedicated NSS store (`~/.config/chromium-dev/.pki/nssdb`)

## Keycloak

- Realm: `enterprise-realm` (Display: "Truwire Systems")
- Client: `editor-client` (Confidential, OIDC)
- SMTP: `auth-mail:1025` (Mailpit internal DNS)
- Realm IaC: `docker/keycloak/enterprise-realm.json` (auto-imported)

## Node.js

- Runtime: `~/.local/share/mise/installs/node/26.8.2/bin/node`
- CA Trust: `NODE_EXTRA_CA_CERTS=$HOME/.local/share/mkcert/rootCA.pem`

## Git Branches

| Branch | Purpose |
| :--- | :--- |
| `master` | Production (Vercel). DO NOT TOUCH. |
| `https-migration` | TLS/mkcert docs |
| `keycloak-init` | Docker Compose, Keycloak, Mailpit, certs |
| `mailpit-init` | Standalone Mailpit docs |
| `agent-skills` | Antigravity skills and rules |

## Branding

- Business Name: **Truwire Systems** (configurable in Keycloak realm, not hardcoded)
- Email Domain: `@truwire.com`
