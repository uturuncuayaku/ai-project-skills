#!/usr/bin/env bash
# Pre-commit security audit for Ajaia Project
# Run from project root: bash .agents/skills/pre-commit-security-audit/scripts/audit.sh

set -uo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0

check() {
  local label="$1"
  local result="$2" # 0 = pass, 1 = fail
  local detail="${3:-}"

  if [ "$result" -eq 0 ]; then
    echo -e "  ${GREEN}✓${NC} ${label}"
    ((PASS++))
  else
    echo -e "  ${RED}✗${NC} ${label}"
    [ -n "$detail" ] && echo -e "    ${YELLOW}→ ${detail}${NC}"
    ((FAIL++))
  fi
}

echo ""
echo "╔══════════════════════════════════════╗"
echo "║   Pre-Commit Security Audit          ║"
echo "╚══════════════════════════════════════╝"
echo ""

# 1. Check current branch is not master
BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
if [ "$BRANCH" = "master" ]; then
  check "Not on master branch" 1 "You are on 'master'. Switch to a feature branch."
else
  check "Not on master branch (on: $BRANCH)" 0
fi

# 2. Check no .pem files staged
PEM_FILES=$(git diff --cached --name-only 2>/dev/null | grep '\.pem$' || true)
if [ -n "$PEM_FILES" ]; then
  check "No .pem files staged" 1 "Staged .pem files: $PEM_FILES"
else
  check "No .pem files staged" 0
fi

# 3. Check mkcert/ is in .gitignore (if mkcert is present or configured)
if [ -d "mkcert" ]; then
  if git check-ignore -q mkcert/ 2>/dev/null; then
    check "mkcert/ is gitignored" 0
  else
    check "mkcert/ is gitignored" 1 "Add 'mkcert/' to .gitignore"
  fi
else
  check "mkcert/ is gitignored (directory not present on this branch)" 0
fi

# 4. Check Docker ports use 127.0.0.1
if [ -f "docker-compose.auth.yml" ]; then
  EXPOSED=$(grep -E '^\s*-\s*"[0-9]+:[0-9]+"' docker-compose.auth.yml || true)
  if [ -n "$EXPOSED" ]; then
    check "Docker ports pinned to 127.0.0.1" 1 "Found 0.0.0.0-bound ports in docker-compose.auth.yml"
  else
    check "Docker ports pinned to 127.0.0.1" 0
  fi
else
  check "Docker ports pinned to 127.0.0.1" 0 # no compose file on this branch
fi

# 5. Check KC_HOSTNAME_PORT not used (deprecated)
if grep -rq 'KC_HOSTNAME_PORT' docker-compose*.yml 2>/dev/null; then
  check "No deprecated KC_HOSTNAME_PORT" 1 "Remove KC_HOSTNAME_PORT; use full URL in KC_HOSTNAME"
else
  check "No deprecated KC_HOSTNAME_PORT" 0
fi

# 6. Check NODE_EXTRA_CA_CERTS in dev:https script (if dev:https is defined)
if [ -f "package.json" ]; then
  if grep -q '"dev:https"' package.json; then
    if grep -q 'NODE_EXTRA_CA_CERTS' package.json; then
      check "NODE_EXTRA_CA_CERTS in dev:https" 0
    else
      check "NODE_EXTRA_CA_CERTS in dev:https" 1 "Add NODE_EXTRA_CA_CERTS to the dev:https script"
    fi
  else
    check "NODE_EXTRA_CA_CERTS (no dev:https script on this branch)" 0
  fi
fi

# 7. Check for plaintext secrets in staged markdown files
STAGED_MD=$(git diff --cached --name-only 2>/dev/null | grep '\.md$' || true)
SECRET_LEAK=0
if [ -n "$STAGED_MD" ]; then
  for f in $STAGED_MD; do
    if git show ":$f" 2>/dev/null | grep -qiE '(client.?secret|password|api.?key)\s*[:=]\s*["\x27]?[A-Za-z0-9+/=]{20,}'; then
      SECRET_LEAK=1
      check "No secrets in $f" 1 "Possible plaintext secret detected"
    fi
  done
fi
if [ "$SECRET_LEAK" -eq 0 ] && [ -n "$STAGED_MD" ]; then
  check "No secrets in staged .md files" 0
fi

# Summary
echo ""
echo "────────────────────────────────────────"
echo -e "  Results: ${GREEN}${PASS} passed${NC}, ${RED}${FAIL} failed${NC}"
echo "────────────────────────────────────────"

if [ "$FAIL" -gt 0 ]; then
  echo -e "\n  ${RED}AUDIT FAILED${NC} — Fix issues before committing.\n"
  exit 1
else
  echo -e "\n  ${GREEN}ALL CHECKS PASSED${NC}\n"
  exit 0
fi
