---
name: ajaia-infra-invariants
description: >-
  Use this skill when editing Docker Compose, TLS certificates, Keycloak
  configuration, Next.js dev scripts, or any infrastructure file. Contains
  the unchanging local stack topology as a reference so agents never need to
  re-explain or re-discover the environment. Also enforces critical invariants
  like loopback port bindings and NODE_EXTRA_CA_CERTS.
---

# Ajaia Infrastructure Invariants

Guards the local development environment against accidental misconfiguration.

## Invariants (MUST Always Hold)

1. **`master` branch is NEVER modified.** It powers the live Vercel deployment.
2. **All Docker ports bind to `127.0.0.1`**, never `0.0.0.0`.
3. **`NODE_EXTRA_CA_CERTS`** must be set in any script that makes server-side
   HTTPS calls to `auth.localhost` (the mkcert CA is not in the system trust
   store).
4. **`mkcert/` directory and `*.pem` files** are in `.gitignore`. Never commit
   private keys.
5. **Keycloak uses `hostname:v2` syntax:** `KC_HOSTNAME` must be a full URL
   (e.g., `https://auth.localhost:8443`), not a bare hostname. The deprecated
   `KC_HOSTNAME_PORT` must not be used.
6. **Realm configuration is IaC:** Any Keycloak realm changes must be exported
   to `docker/keycloak/enterprise-realm.json` and mounted with `--import-realm`.
7. **Firefox is clean.** The mkcert Root CA is ONLY in Chrome's NSS DB
   (`~/.pki/nssdb`), never in Firefox.
8. **Branding is configurable.** "Truwire Systems" and `@truwire.com` live in
   Keycloak realm config and environment variables, not hardcoded in source.

## Validation Checklist

Before committing infrastructure changes, verify:

- [ ] `docker-compose.auth.yml` ports use `127.0.0.1:` prefix
- [ ] No `.pem` files are staged (`git diff --cached --name-only | grep -v '\.pem'`)
- [ ] `KC_HOSTNAME_PORT` does not appear anywhere
- [ ] `NODE_EXTRA_CA_CERTS` is present in `dev:https` script
- [ ] Realm export is current if Keycloak config was changed

## References

- [Full Stack Topology](./references/topology.md) — Domains, ports, certs,
  credentials, and branch map.
