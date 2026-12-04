#!/bin/bash
# Prépare une session cloud Claude Code : Flutter (analyze/test), Deno (Edge
# Functions) et, en option, psql + pg_prove pour `supabase/tests/run_dev.sh`
# (tests contre le projet Supabase de DÉVELOPPEMENT en ligne ; aucune base locale).
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

FLUTTER_DIR=/opt/flutter
if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
export PATH="$FLUTTER_DIR/bin:$PATH"
echo "export PATH=\"$FLUTTER_DIR/bin:\$PATH\"" >> "${CLAUDE_ENV_FILE:-/dev/null}"
flutter --disable-analytics >/dev/null 2>&1 || true
flutter --version >/dev/null

cd "$CLAUDE_PROJECT_DIR"
flutter pub get

# Clients pour run_dev.sh (pas de serveur PostgreSQL local).
if ! command -v pg_prove >/dev/null 2>&1; then
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq postgresql-client libtap-parser-sourcehandler-pgtap-perl >/dev/null || true
fi

# Deno (Edge Functions Supabase : supabase/functions)
if [ ! -x /opt/deno/deno ]; then
  mkdir -p /opt/deno
  curl -sSL -o /tmp/deno.zip https://github.com/denoland/deno/releases/download/v2.5.4/deno-x86_64-unknown-linux-gnu.zip
  python3 -c "import zipfile; zipfile.ZipFile('/tmp/deno.zip').extractall('/opt/deno')"
  chmod +x /opt/deno/deno
  rm -f /tmp/deno.zip
fi
echo 'export PATH="/opt/deno:$PATH"' >> "${CLAUDE_ENV_FILE:-/dev/null}"
