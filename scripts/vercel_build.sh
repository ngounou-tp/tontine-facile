#!/bin/bash
# Build Vercel du dépôt connecté (chaque push) : installe Flutter, écrit
# env/dev.json depuis les variables du projet Vercel, construit build/web.
# Appelé par la buildCommand de vercel.json ; utilisable aussi en local.
#
# Variables du projet Vercel (Settings → Environment Variables) :
#   SUPABASE_URL, SUPABASE_ANON_KEY (clé publique), GOOGLE_SERVER_CLIENT_ID (facultatif)
#   APP_WEB_URL (facultatif, par défaut https://djanguibook.vercel.app)
# Backend : projet Supabase de DÉVELOPPEMENT tant que la production n'existe pas.
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.44.4}"
ENV="${APP_ENV_NAME:-dev}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

# Flutter : absent des machines de build Vercel, installé à la version du projet.
if [ -n "${VERCEL:-}" ] || ! command -v flutter >/dev/null; then
  SDK="$ROOT/.flutter-sdk"
  if [ ! -x "$SDK/bin/flutter" ]; then
    echo "Installation de Flutter $FLUTTER_VERSION…"
    git clone --quiet --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$SDK"
  fi
  export PATH="$SDK/bin:$PATH"
  command -v unzip >/dev/null || dnf install -y -q unzip
fi
export CI=true
flutter config --no-analytics --no-cli-animations >/dev/null
flutter --version

FICHIER="env/$ENV.json"
if [ ! -f "$FICHIER" ]; then
  : "${SUPABASE_URL:?SUPABASE_URL manquant : à définir dans les variables du projet Vercel}"
  : "${SUPABASE_ANON_KEY:?SUPABASE_ANON_KEY manquant : à définir dans les variables du projet Vercel}"
  mkdir -p env
  APP_ENV="$ENV" node -e '
    const e = process.env;
    require("fs").writeFileSync(process.argv[1], JSON.stringify({
      APP_ENV: e.APP_ENV,
      SUPABASE_URL: e.SUPABASE_URL,
      SUPABASE_ANON_KEY: e.SUPABASE_ANON_KEY,
      GOOGLE_SERVER_CLIENT_ID: e.GOOGLE_SERVER_CLIENT_ID || "",
    }));' "$FICHIER"
fi

flutter pub get
flutter build web --release \
  --dart-define-from-file="$FICHIER" \
  --dart-define=APP_WEB_URL="${APP_WEB_URL:-https://djanguibook.vercel.app}"

# Vérification des liens d'application (Android App Links) : un dossier
# caché n'est pas garanti par le build.
if [ -d web/.well-known ]; then
  mkdir -p build/web/.well-known
  cp web/.well-known/* build/web/.well-known/
fi
