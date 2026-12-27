---
name: pre-commit-security-audit
description: >-
  Use this skill before committing, merging branches, or writing handoff documents.
  Runs an automated security checklist to catch plaintext secrets, exposed keys,
  unpinned 0.0.0.0 network ports, and verify branch protections.
---

# Pre-Commit Security Audit

Fast, automated security hygiene audit before any git commit or branch merge.

## When to Trigger

- Before committing changes that touch infrastructure, auth, environment, or config files.
- Before merging feature branches into main/master.
- Before exporting or writing handoff documentation.

## Procedure

1. **Run the Automated Audit Script:**
   - **Linux / macOS (Bash):**
     ```bash
     bash .agents/skills/pre-commit-security-audit/scripts/audit.sh
     ```
   - **Windows (PowerShell):**
     ```powershell
     powershell -ExecutionPolicy Bypass -File .agents\skills\pre-commit-security-audit\scripts\audit.ps1
     ```
2. **Review Checks:**
   - [ ] Not committing directly to production/protected branches (`main` / `master`)
   - [ ] No private keys (`.pem`, `.key`, `id_rsa`) in staged index
   - [ ] Environment / secret files correctly gitignored (`.env`, `credentials/`)
   - [ ] No unpinned `0.0.0.0` listening ports in container configs (use `127.0.0.1:`)
   - [ ] Regex scan across staged markdown and code files for high-entropy secrets or passwords
3. **Block on Failure:** If any check fails, do not proceed with `git commit`. Remediate the issue first.
