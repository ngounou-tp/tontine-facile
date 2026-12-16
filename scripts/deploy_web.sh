#!/bin/bash
# Construit la version web et la publie sur Vercel depuis ce poste. Chaque
# push sur le dépôt est déjà publié par Vercel (vercel.json, dépôt connecté).
#
#   scripts/deploy_web.sh dev            # projet Supabase de développement
#   scripts/deploy_web.sh dev --preview  # URL d'aperçu, sans toucher au site
#
# Prérequis : `npx -y vercel@latest login` (une fois) ; en CI, VERCEL_TOKEN,
# VERCEL_ORG_ID et VERCEL_PROJECT_ID dans l'environnement.
# APP_WEB_URL (adresse publique des liens de paiement) : par défaut
# https://djanguibook.vercel.app.
set -euo pipefail

ENV="${1:-dev}"
MODE="${2:---prod}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

FICHIER="env/$ENV.json"
[ -f "$FICHIER" ] || { echo "$FICHIER introuvable (copier $FICHIER.example)." >&2; exit 1; }
APP_WEB_URL="${APP_WEB_URL:-https://djanguibook.vercel.app}"

# Même build que Vercel à chaque push (scripts/vercel_build.sh).
APP_ENV_NAME="$ENV" APP_WEB_URL="$APP_WEB_URL" bash scripts/vercel_build.sh

# Réglages de service (réécritures, en-têtes) de vercel.json, sans ceux du
# build : ici, Vercel publie build/web tel quel.
node -e '
  const fs = require("fs");
  const c = JSON.parse(fs.readFileSync("vercel.json", "utf8"));
  for (const k of ["framework", "installCommand", "buildCommand", "outputDirectory"]) delete c[k];
  fs.writeFileSync("build/web/vercel.json", JSON.stringify(c, null, 2));'

VERCEL=(npx -y vercel@latest)
JETON=()
[ -n "${VERCEL_TOKEN:-}" ] && JETON=(--token "$VERCEL_TOKEN")
PROJET="${VERCEL_PROJECT_NAME:-djanguibook}"

# Le projet Vercel est lié à la racine du dépôt (.vercel/, ignoré par git) :
# build/web est recréé à chaque build, le lien y est recopié. En CI,
# VERCEL_ORG_ID et VERCEL_PROJECT_ID suffisent.
if [ -z "${VERCEL_PROJECT_ID:-}" ]; then
  if [ ! -f .vercel/project.json ]; then
    "${VERCEL[@]}" project add "$PROJET" "${JETON[@]}" || true
    "${VERCEL[@]}" link --yes --project "$PROJET" "${JETON[@]}"
  fi
  mkdir -p build/web/.vercel
  cp .vercel/project.json build/web/.vercel/project.json
fi

if [ "$MODE" = "--preview" ]; then
  "${VERCEL[@]}" deploy build/web --yes "${JETON[@]}"
else
  "${VERCEL[@]}" deploy build/web --prod --yes "${JETON[@]}"
fi
