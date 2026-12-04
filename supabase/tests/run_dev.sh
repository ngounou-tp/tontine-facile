#!/bin/bash
# Tests du backend contre le projet Supabase de DÉVELOPPEMENT, en ligne :
#   1. base de données : RLS et fonctions SQL (pgTAP), chaque fichier dans une
#      transaction annulée — rien ne reste dans la base ;
#   2. repositories Dart, puis Edge Functions (Deno), contre la vraie API :
#      comptes de test jetables, supprimés à la fin.
#
#   SUPABASE_DB_URL=... SUPABASE_SECRET_KEY=... supabase/tests/run_dev.sh
#
# Variables (jamais versionnées) :
#   SUPABASE_DB_URL      connexion Postgres du projet dev (Dashboard › Connect ›
#                        « Session pooler ») — étape 1, nécessite psql et pg_prove
#   SUPABASE_SECRET_KEY  clé secrète `sb_secret_…` du projet dev — étape 2
# L'URL et la clé publique viennent de env/dev.json (ou de SUPABASE_URL et
# SUPABASE_ANON_KEY). Une étape sans ses variables est sautée, pas échouée.
#
# Garde-fou : refuse de tourner si la cible est le projet de production
# (env/prod.json ou PROD_SUPABASE_REF).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

lire() { # lire <fichier.json> <clé>
  [ -f "$1" ] || return 0
  grep -o "\"$2\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$1" | sed -E 's/.*:[[:space:]]*"([^"]*)"/\1/'
}
ref_de() { echo "$1" | sed -E 's#^https://([^.]+)\.supabase\.co.*#\1#'; }

export SUPABASE_URL="${SUPABASE_URL:-$(lire env/dev.json SUPABASE_URL)}"
export SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY:-$(lire env/dev.json SUPABASE_ANON_KEY)}"
if [ -z "$SUPABASE_URL" ]; then
  echo "SUPABASE_URL du projet dev introuvable (env/dev.json)." >&2
  exit 1
fi
REF_DEV="$(ref_de "$SUPABASE_URL")"
REF_PROD="${PROD_SUPABASE_REF:-$(ref_de "$(lire env/prod.json SUPABASE_URL)")}"

if [ -n "$REF_PROD" ] && [ "$REF_DEV" = "$REF_PROD" ]; then
  echo "Refusé : env/dev.json pointe vers le projet de PRODUCTION ($REF_PROD)." >&2
  exit 1
fi
if [ -n "${SUPABASE_DB_URL:-}" ]; then
  if [ -n "$REF_PROD" ] && [[ "$SUPABASE_DB_URL" == *"$REF_PROD"* ]]; then
    echo "Refusé : SUPABASE_DB_URL désigne le projet de PRODUCTION." >&2
    exit 1
  fi
  if [[ "$SUPABASE_DB_URL" != *"$REF_DEV"* ]]; then
    echo "Refusé : SUPABASE_DB_URL ne désigne pas le projet dev ($REF_DEV)." >&2
    exit 1
  fi
fi
echo "Projet de développement : $REF_DEV"

# ---------------------------------------------------------------- 1. pgTAP
if [ -n "${SUPABASE_DB_URL:-}" ]; then
  PSQL=(psql "$SUPABASE_DB_URL" -v ON_ERROR_STOP=1 -q)
  "${PSQL[@]}" -c "create extension if not exists pgtap with schema extensions"
  "${PSQL[@]}" -f supabase/tests/bootstrap/test_helpers.sql
  pg_prove -d "$SUPABASE_DB_URL" supabase/tests/database/*.sql
else
  echo "SUPABASE_DB_URL absent : tests pgTAP ignorés."
fi

# ------------------------------------------------------- 2. API (Dart, Deno)
if [ -n "${SUPABASE_SECRET_KEY:-}" ]; then
  flutter test test/integration --concurrency=1 "$@"
  DENO="${DENO_BIN:-$(command -v deno || true)}"
  if [ -n "$DENO" ]; then
    (cd supabase/functions && NO_COLOR=1 "$DENO" test --allow-env --allow-net tests/integration/)
  else
    echo "Deno absent : tests d'intégration des Edge Functions ignorés."
  fi
else
  echo "SUPABASE_SECRET_KEY absent : tests d'intégration ignorés."
fi
