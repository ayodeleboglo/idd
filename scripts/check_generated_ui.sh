#!/usr/bin/env bash
# Review harness for generated UI (Lovable or otherwise).
#
# WHY: generated screens look finished and are not. This catches the small set of
# mistakes that are both common in generated UI and expensive here: a key in the
# browser bundle, a database connection in the frontend, a hardcoded tenant, and
# a fetch straight to a host that is not the API contract.
#
# WHAT IT IS NOT: a review. It does not know whether the screen respects consent
# scope, whether it shows a person's data to the wrong role, or whether it is
# accessible. It is the cheap first pass before a human reads the diff.
#
# Usage: ./scripts/check_generated_ui.sh path/to/exported-ui
set -uo pipefail

DIR="${1:-}"
[[ -n "$DIR" && -d "$DIR" ]] || { echo "usage: $0 <exported-ui-dir>" >&2; exit 2; }

fail=0
say() { printf '%s\n' "$*"; }

say "== generated UI review: $DIR"

# 1. Shape: an export with no package.json is not an export.
if [[ -f "$DIR/package.json" ]]; then
  say "[ok]   package.json present"
else
  say "[HIGH] no package.json — this may be a screenshot dump, not code"
  fail=1
fi

# 2. Secrets in the bundle. Any of these in a frontend is a live credential.
if grep -rInE '(sk-[A-Za-z0-9_-]{12,}|AIza[0-9A-Za-z_-]{20,}|service_role|SUPABASE_SERVICE|-----BEGIN [A-Z ]*PRIVATE KEY-----)' "$DIR" 2>/dev/null; then
  say "[HIGH] credential-shaped string found in UI code"
  fail=1
else
  say "[ok]   no credential-shaped strings"
fi

# 3. The browser must never hold a database connection.
if grep -rInE '(postgres(ql)?://|mysql://|:5432|cloudsql)' "$DIR" 2>/dev/null; then
  say "[HIGH] database connection string in frontend code"
  fail=1
else
  say "[ok]   no database connection strings"
fi

# 4. Tenant identifiers hardcoded in a component are a cross-tenant leak waiting
#    for the first demo.
if grep -rInE "tenant_?[Ii]d['\"]?\s*[:=]\s*['\"][0-9a-f-]{8,}" "$DIR" 2>/dev/null; then
  say "[HIGH] hardcoded tenant id"
  fail=1
else
  say "[ok]   no hardcoded tenant ids"
fi

# 5. Requests to a host that is not the configured API base. Generated apps
#    often call a placeholder backend that someone will later point at production.
if grep -rInE "fetch\(\s*['\"]https?://" "$DIR" 2>/dev/null | grep -vE "(localhost|127\.0\.0\.1|import\.meta\.env)" ; then
  say "[MEDIUM] absolute fetch URL in a component; should use the API base from config"
else
  say "[ok]   no absolute fetch URLs"
fi

# 6. Synthetic-data markers that should never survive into a real screen.
if grep -rInE '(John Doe|Jane Doe|123 Main St|555-01[0-9]{2}|MRN[: ])' "$DIR" 2>/dev/null; then
  say "[MEDIUM] placeholder personal data; confirm it is fixture-only"
else
  say "[ok]   no obvious placeholder personal data"
fi

# 7. Raw HTML injection in a screen that renders user-entered incident text.
if grep -rIn 'dangerouslySetInnerHTML' "$DIR" 2>/dev/null; then
  say "[MEDIUM] dangerouslySetInnerHTML found; incident narratives are user input"
else
  say "[ok]   no dangerouslySetInnerHTML"
fi

if [[ "$fail" -ne 0 ]]; then
  say "== RESULT: blocked. Fix the HIGH findings before review."
  exit 1
fi
say "== RESULT: no HIGH findings. This is not an approval; read the diff."
