#!/usr/bin/env bash
# Controlla le variabili Supabase prima di una build pubblica.
# Esce con errore se mancano, o se la chiave non è una "publishable":
# una chiave segreta dentro un'app pubblica darebbe accesso a tutto il database.
set -euo pipefail

if [ -z "${SUPABASE_URL:-}" ] || [ -z "${SUPABASE_PUBLISHABLE_KEY:-}" ]; then
  echo "::error::Variabili Supabase mancanti (SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY)"
  exit 1
fi

case "$SUPABASE_PUBLISHABLE_KEY" in
  sb_publishable_*) ;;
  *)
    echo "::error::SUPABASE_PUBLISHABLE_KEY deve iniziare con sb_publishable_ (mai una chiave segreta)"
    exit 1
    ;;
esac

echo "Variabili Supabase ok"
