# DjanguiBook

App Flutter (Riverpod, go_router, Firebase) de gestion de tontines. Interface en français.

## Design — exigence « designer senior »

Pour tout travail sur l'interface (écran, widget, thème, animation dans `lib/`) :

1. Charger d'abord la skill `flutter-design-bridge` : elle traduit en Flutter les règles des skills web
   et fixe les apps de référence (Wave, Revolut, Cash App, Lydia, Linear…).
2. Puis la skill adaptée à la tâche :
   - philosophie, finitions, revue d'UI → `emil-design-eng`
   - nouvelle animation → `animate` · revue d'une animation → `review-animations`
   - audit global du mouvement → `improve-animations` · trouver où animer → `find-animation-opportunities`
   - gestes, springs, profondeur, typographie fine → `apple-design`
   - refonte d'un écran existant → `redesign-skill` · direction visuelle → `taste-skill`, `soft-skill`, `minimalist-skill`
   - tester avec des données extrêmes → `break-ui`
3. Tokens uniquement depuis `lib/app/theme.dart` (`AppColors`, `AppSpacing`, `AppTypography`, `AppTheme`).
4. Vérifier le rendu réel avec le MCP `dart` (lancer l'app, hot reload, inspecteur, tests), et partir des
   maquettes via le MCP `figma` quand un lien Figma est fourni.

## Commandes

- Tests : `flutter test`
- Analyse : `flutter analyze`
- Backend contre le projet Supabase de DÉVELOPPEMENT (pgTAP, repositories, Edge Functions) :
  `SUPABASE_DB_URL=... SUPABASE_SECRET_KEY=... supabase/tests/run_dev.sh` — jamais contre la production
- Déploiement : `supabase/deploy.sh dev` puis, une fois validé, `supabase/deploy.sh prod`
- Edge Functions (Deno) : `cd supabase/functions && deno test tests/*.ts`
- Web (Vercel, backend dev tant que la prod n'existe pas) : `scripts/deploy_web.sh dev` (`--preview` pour
  une adresse de prévisualisation) ; en continu : chaque push est construit par Vercel (dépôt connecté, `vercel.json` → `scripts/vercel_build.sh`,
  variables `SUPABASE_URL`/`SUPABASE_ANON_KEY`/`GOOGLE_SERVER_CLIENT_ID` dans le projet Vercel). Les liens de
  paiement publics (`/p/<jeton>`) vivent sur cette version web.

## Backend

Deux projets Supabase en ligne, aucune pile locale : développement (`env/dev.json`, `APP_ENV=dev`) et
production (`env/prod.json`, `APP_ENV=prod`). Supabase (Postgres + RLS) : schéma et fonctions dans `supabase/migrations/`. Toute écriture sensible passe
par la RLS ou une fonction SQL ; chaque nouvelle règle d'accès a son test pgTAP dans `supabase/tests/database/`.

Marché : l'argent payé dans l'application ne passe que par l'Edge Function `marketplace-escrow` (séquestre,
clé d'idempotence par paiement) ; un paiement hors application exige une preuve. Secrets du projet dev :
`PAIEMENTS_SIMULES=true` (aucun argent réel) et `DEMO_SEED_ENABLED=true` (`seed-demo`, jamais en production).
