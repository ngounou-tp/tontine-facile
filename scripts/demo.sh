#!/bin/bash
# La démo de DjanguiBook, branchée ou retirée en une commande — projet
# Supabase de DÉVELOPPEMENT seulement (env/dev.json).
#
#   scripts/demo.sh on     active la démo : secret DEMO_SEED_ENABLED, fonction
#                          seed-demo, comptes de chaque parcours et données
#   scripts/demo.sh reset  remet comptes et données à neuf
#   scripts/demo.sh off    retire TOUT : données et comptes @demo.djanguibook.test,
#                          fonction seed-demo, secret DEMO_SEED_ENABLED
#   scripts/demo.sh status la démo est-elle active, et avec quels comptes ?
#
# L'app de dev le voit seule : l'écran de connexion propose les comptes de
# démonstration tant que la démo est active, et plus rien une fois retirée.
# Une version de production n'embarque pas ce panneau (APP_ENV=prod).
set -euo pipefail

ACTION="${1:-}"
case "$ACTION" in on | reset | off | status) ;; *)
  echo "Usage : scripts/demo.sh on|reset|off|status" >&2
  exit 1
  ;;
esac

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
lire() { grep -o "\"$2\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$1" | sed -E 's/.*:[[:space:]]*"([^"]*)"/\1/'; }

[ -f env/dev.json ] || { echo "env/dev.json introuvable." >&2; exit 1; }
[ "$(lire env/dev.json APP_ENV)" = "dev" ] || { echo "Refusé : env/dev.json n'annonce pas APP_ENV=dev." >&2; exit 1; }
URL="$(lire env/dev.json SUPABASE_URL)"
REF="$(echo "$URL" | sed -E 's#^https://([^.]+)\.supabase\.co.*#\1#')"
# Jamais la production, même par erreur de fichier.
if [ -f env/prod.json ] && grep -q "$REF" env/prod.json; then
  echo "Refusé : ce projet est celui de la PRODUCTION ($REF)." >&2
  exit 1
fi

export SUPABASE_YES=1
CLI=(${SUPABASE_CLI:-npx -y supabase@3})

# Clé secrète du projet dev, lue au moment de l'appel, jamais affichée.
cle_secrete() {
  "${CLI[@]}" projects api-keys --remote="$REF" --reveal -o json 2>/dev/null | python -I -c "
import json, sys
brut = sys.stdin.read(); i = min(x for x in (brut.find('['), brut.find('{')) if x >= 0)
d = json.loads(brut[i:]); cles = d if isinstance(d, list) else d.get('keys') or d.get('api_keys') or []
print(next(k['api_key'] for k in cles if k.get('type') == 'secret'))"
}

appeler() {
  curl -sS -X POST "$URL/functions/v1/seed-demo" \
    -H "apikey: $(cle_secrete)" -H 'Content-Type: application/json' \
    -d "{\"action\":\"$1\"}"
  echo
}

case "$ACTION" in
  on)
    echo "→ Démo sur le projet de développement $REF"
    "${CLI[@]}" secrets set DEMO_SEED_ENABLED=true --remote="$REF" > /dev/null
    "${CLI[@]}" functions deploy seed-demo --remote="$REF" > /dev/null
    appeler seed
    echo "✓ Démo active : les comptes apparaissent sur l'écran de connexion de l'app de dev."
    ;;
  reset)
    appeler seed
    echo "✓ Démo remise à neuf."
    ;;
  status)
    appeler status
    ;;
  off)
    echo "→ Retrait complet de la démo sur $REF"
    appeler purge || true
    "${CLI[@]}" functions delete seed-demo --remote="$REF" > /dev/null 2>&1 || true
    "${CLI[@]}" secrets unset DEMO_SEED_ENABLED --remote="$REF" > /dev/null 2>&1 || true
    echo "✓ Démo retirée : données, comptes, fonction et secret."
    ;;
esac
