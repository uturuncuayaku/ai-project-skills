---
name: pre-commit-security-audit
description: >-
  Use this skill before committing, merging branches, or writing handoff
  documents. Runs a fast security checklist to catch plaintext secrets in
  Markdown or env files, verify loopback port bindings, confirm mkcert
  directories are gitignored, and check that the master branch is untouched.
---

# Pre-Commit Security Audit

Fast security hygiene check before any git commit or branch merge.

## When to Trigger

- Before every `git commit` that touches infrastructure, auth, or config files
- Before writing handoff reports or architecture documents
- Before merging any branch into another

## Procedure

### 1. Run the Audit Script

Execute the automated checker:

```bash
bash .agents/skills/pre-commit-security-audit/scripts/audit.sh
```

### 2. Manual Checks (If Script Passes)

- [ ] No client secrets, passwords, or API keys in staged `.md` files
- [ ] No `mkcert/` or `*.pem` files in `git diff --cached --name-only`
- [ ] Docker ports in `docker-compose.auth.yml` use `127.0.0.1:` prefix
- [ ] `KC_HOSTNAME_PORT` does not appear in any file
- [ ] Current branch is NOT `master` (unless deploying)

### 3. Report

If any check fails, STOP the commit and fix the issue before proceeding.
Output the specific failure with remediation instructions.
