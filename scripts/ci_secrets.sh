#!/bin/bash
# Configure les secrets GitHub de la publication web automatique
# (.github/workflows/web.yml), sans jamais les afficher.
#
#   VERCEL_TOKEN=<jeton> scripts/ci_secrets.sh
#
# Prérequis : GitHub CLI connecté (`gh auth login`), le projet Vercel lié
# (.vercel/project.json, créé par scripts/deploy_web.sh) et env/dev.json.
# Le jeton Vercel se crée sur https://vercel.com/account/tokens.
# Les valeurs passent par l'entrée standard de `gh`, jamais en argument.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

command -v gh >/dev/null || { echo "GitHub CLI (gh) introuvable : https://cli.github.com" >&2; exit 1; }
[ -n "${VERCEL_TOKEN:-}" ] || { echo "VERCEL_TOKEN manquant (https://vercel.com/account/tokens)." >&2; exit 1; }
[ -f .vercel/project.json ] || { echo ".vercel/project.json introuvable : lancer d'abord scripts/deploy_web.sh dev." >&2; exit 1; }
[ -f env/dev.json ] || { echo "env/dev.json introuvable." >&2; exit 1; }

lire() { python -c "import json,sys;print(json.load(open(sys.argv[1])).get(sys.argv[2]) or '',end='')" "$1" "$2"; }

poser() {
  local nom="$1" valeur="$2"
  if [ -z "$valeur" ]; then
    echo "  $nom : vide, ignoré"
    return
  fi
  printf '%s' "$valeur" | gh secret set "$nom" >/dev/null
  echo "  $nom : ok"
}

echo "Secrets du dépôt $(gh repo view --json nameWithOwner -q .nameWithOwner) :"
poser VERCEL_TOKEN "$VERCEL_TOKEN"
poser VERCEL_ORG_ID "$(lire .vercel/project.json orgId)"
poser VERCEL_PROJECT_ID "$(lire .vercel/project.json projectId)"
poser DEV_SUPABASE_URL "$(lire env/dev.json SUPABASE_URL)"
poser DEV_SUPABASE_ANON_KEY "$(lire env/dev.json SUPABASE_ANON_KEY)"
poser GOOGLE_SERVER_CLIENT_ID "$(lire env/dev.json GOOGLE_SERVER_CLIENT_ID)"
echo "Fait. Le prochain push sur develop publie https://djanguibook.vercel.app (ou : gh workflow run web.yml)."
