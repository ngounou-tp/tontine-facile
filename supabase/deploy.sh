#!/bin/bash
# Déploie le backend sur l'un des deux projets Supabase en ligne :
# réglages (`config push` : auth, API, stockage — avec les surcharges
# `[remotes.dev]` sur le projet de développement), migrations (`db push`),
# puis Edge Functions.
#
#   supabase/deploy.sh dev     # projet de développement (env/dev.json)
#   supabase/deploy.sh prod    # projet de production (env/prod.json), après confirmation
#
# Toujours `dev` d'abord : une migration n'arrive en production qu'après y
# avoir tourné et passé `supabase/tests/run_dev.sh`.
# CLI : `npx -y supabase@3` par défaut (ou SUPABASE_CLI=supabase). La
# première fois, `npx -y supabase@3 login`. Avec la CLI v3, `--remote` est
# indispensable : sans lui, `db push` vise une pile locale qui n'existe pas.
set -euo pipefail

ENV="${1:-}"
if [ "$ENV" != "dev" ] && [ "$ENV" != "prod" ]; then
  echo "Usage : supabase/deploy.sh dev|prod" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
FICHIER="env/$ENV.json"
if [ ! -f "$FICHIER" ]; then
  echo "$FICHIER introuvable (copier $FICHIER.example)." >&2
  exit 1
fi
URL="$(grep -o '"SUPABASE_URL"[[:space:]]*:[[:space:]]*"[^"]*"' "$FICHIER" | sed -E 's/.*:[[:space:]]*"([^"]*)"/\1/')"
REF="$(echo "$URL" | sed -E 's#^https://([^.]+)\.supabase\.co.*#\1#')"
if [ -z "$REF" ] || [ "$REF" = "$URL" ]; then
  echo "SUPABASE_URL invalide dans $FICHIER : $URL" >&2
  exit 1
fi
APP_ENV="$(grep -o '"APP_ENV"[[:space:]]*:[[:space:]]*"[^"]*"' "$FICHIER" | sed -E 's/.*:[[:space:]]*"([^"]*)"/\1/')"
if [ "$APP_ENV" != "$ENV" ]; then
  echo "$FICHIER annonce APP_ENV=\"$APP_ENV\" au lieu de \"$ENV\" : vérifiez le fichier." >&2
  exit 1
fi

if [ "$ENV" = "prod" ]; then
  if [ -f env/dev.json ] && grep -q "$REF" env/dev.json; then
    echo "Refusé : dev et prod désignent le même projet ($REF)." >&2
    exit 1
  fi
  read -r -p "Déployer en PRODUCTION ($REF) ? Retapez le ref du projet : " CONFIRMATION
  [ "$CONFIRMATION" = "$REF" ] || { echo "Annulé."; exit 1; }
fi

# Google est activé en production (supabase/config.toml) : sans ses
# identifiants, `config push` enverrait un fournisseur vide.
if [ "$ENV" = "prod" ] && { [ -z "${GOOGLE_WEB_CLIENT_ID:-}" ] || [ -z "${GOOGLE_CLIENT_SECRET:-}" ]; }; then
  echo "Exportez GOOGLE_WEB_CLIENT_ID et GOOGLE_CLIENT_SECRET (connexion Google) avant de déployer la production." >&2
  exit 1
fi

CLI=(${SUPABASE_CLI:-npx -y supabase@3})
echo "→ $ENV : projet $REF"
"${CLI[@]}" link --project-ref "$REF"
"${CLI[@]}" config push
"${CLI[@]}" db push --remote
"${CLI[@]}" functions deploy send-invitation-email --remote="$REF"
for FONCTION in marketplace-escrow payment-link tontine-payments reconcile; do
  "${CLI[@]}" functions deploy "$FONCTION" --remote="$REF"
done
# La démo (fonction seed-demo, comptes et données fictives) ne passe pas par
# ici : `scripts/demo.sh on|reset|off`, projet de dev seulement.
echo "✓ $ENV à jour."
