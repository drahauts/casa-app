#!/usr/bin/env bash
# Test della guardia: bash tool/ci/check_supabase_vars_test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
fail=0

expect() { # expect <codice atteso> <descrizione> <url> <chiave>
  SUPABASE_URL="$3" SUPABASE_PUBLISHABLE_KEY="$4" bash "$here/check_supabase_vars.sh" >/dev/null 2>&1
  local got=$?
  if [ "$got" -eq "$1" ]; then echo "ok   - $2"; else echo "FAIL - $2 (atteso $1, ottenuto $got)"; fail=1; fi
}

expect 1 "URL mancante"                 ""                           "sb_publishable_abc"
expect 1 "chiave mancante"              "https://x.supabase.co"      ""
expect 1 "chiave segreta sb_secret_"    "https://x.supabase.co"      "sb_secret_abc"
expect 1 "chiave legacy JWT (eyJ...)"   "https://x.supabase.co"      "eyJhbGciOiJIUzI1NiJ9.x.y"
expect 0 "chiave publishable valida"    "https://x.supabase.co"      "sb_publishable_abc"

exit $fail
