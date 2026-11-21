#!/usr/bin/env bash
# Universal Pre-Commit Security Audit Template
# Adapt this script for each project's unique security constraints.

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

# 1. Protected branch check
BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
if [ "$BRANCH" = "main" ] || [ "$BRANCH" = "master" ]; then
  check "Not on protected branch ($BRANCH)" 1 "Create and work on a feature branch instead."
else
  check "Not on protected branch (active: $BRANCH)" 0
fi

# 2. Check no private keys staged
KEY_FILES=$(git diff --cached --name-only 2>/dev/null | grep -iE '\.(pem|key|pkcs12|pfx)$' || true)
if [ -n "$KEY_FILES" ]; then
  check "No private key files staged" 1 "Staged key files: $KEY_FILES"
else
  check "No private key files staged" 0
fi

# 3. Check for plaintext secret strings in staged markdown/text files
STAGED_DOCS=$(git diff --cached --name-only 2>/dev/null | grep -iE '\.(md|txt|env|json)$' || true)
SECRET_LEAK=0
if [ -n "$STAGED_DOCS" ]; then
  for f in $STAGED_DOCS; do
    if git show ":$f" 2>/dev/null | grep -qiE '(client.?secret|password|api.?key|bearer.?token)\s*[:=]\s*["\x27]?[A-Za-z0-9+/=_-]{20,}'; then
      SECRET_LEAK=1
      check "No leaked secrets in $f" 1 "Possible high-entropy credential detected."
    fi
  done
fi
if [ "$SECRET_LEAK" -eq 0 ] && [ -n "$STAGED_DOCS" ]; then
  check "No high-entropy secrets in staged docs" 0
fi

echo ""
echo "────────────────────────────────────────"
echo -e "  Results: ${GREEN}${PASS} passed${NC}, ${RED}${FAIL} failed${NC}"
echo "────────────────────────────────────────"

if [ "$FAIL" -gt 0 ]; then
  echo -e "\n  ${RED}AUDIT FAILED${NC} — Resolve issues before committing.\n"
  exit 1
else
  echo -e "\n  ${GREEN}ALL CHECKS PASSED${NC}\n"
  exit 0
fi
