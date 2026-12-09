# DjanguiBook

## Objectif
DjanguiBook (anciennement TontineFacile) est une application mobile Flutter de gestion de groupes d'épargne
et d'achat solidaires, très répandus en Afrique de l'Ouest et Centrale. Un même compte peut gérer ou rejoindre
plusieurs groupes de natures différentes :
- **Tontine** : une administratrice crée et paramètre son groupe, invite ses membres, suit l'échéancier des
  tours et la collecte des cotisations ; chaque membre suit sa situation, déclare ses paiements et consulte le
  fonctionnement du groupe.
- **Boutique** : un commerçant ouvre sa boutique, renseigne son compte de versement Mobile Money et propose
  à ses clients des achats payés par cotisations échelonnées.

## Fonctionnalités principales
- **Authentification** : création de compte (email/mot de passe, Google, Apple), connexion, confirmation
  d'email, mot de passe oublié par lien profond (`djanguibook://login-callback`), suppression du compte depuis
  les Réglages (exigence des stores).
- **Accueil et choix du parcours** : présentation de l'app, puis trois chemins — créer une tontine, ouvrir une
  boutique ou rejoindre un groupe avec un code à 6 caractères — et un lien « Acheter à crédit » vers le marché
  pour qui ne veut ni gérer ni rejoindre une tontine.
- **Plusieurs groupes par compte** : rôles propres à chaque groupe (propriétaire, président, trésorier,
  commissaire aux comptes, membre), page « Mes groupes » pour passer de l'un à l'autre, en créer ou en rejoindre.
- **Français et anglais** : toute l'interface, les montants et les dates suivent la langue du téléphone ou
  celle choisie dans les Réglages.
- **Gestion de la tontine** : nom, montant par nom, nombre de noms, pénalités et délai de grâce, fréquence des
  échéances, mode de répartition des parts — modifiable tant que l'échéancier n'a pas démarré.
- **Gestion des membres** : invitation (code et e-mail automatique), activation/désactivation, attribution de
  noms (parts entières ou fractionnées) à un ou plusieurs membres.
- **Échéancier** : génération automatique des tours une fois tous les noms attribués, réorganisation par
  glisser-déposer (avec motif et historique des changements) tant qu'un tour n'a pas été remis.
- **Cotisations** : saisie par l'administratrice pour chaque tour, avec calcul automatique des pénalités de
  retard selon les règles définies.
- **Déclarations de paiement** : un membre déclare un paiement (montant, date, preuve photo obligatoire) ;
  l'administratrice valide ou refuse avec motif ; un membre peut soumettre une nouvelle déclaration après un
  refus ou un paiement partiel.
- **Tableau de bord administratrice** : statistiques (membres actifs, taux de collecte, paiements à temps/en
  retard), tour en cours, déclarations en attente, accès rapide aux membres.
- **Espace membre** : situation personnelle (noms détenus, montants dus/versés), historique des cotisations et
  déclarations, et accès en lecture seule aux écrans de l'administratrice pour une transparence totale.
- **Boutiques** :
  - ouverture guidée en 4 étapes (identité et catégorie, contact, compte de versement, vérification), avec
    numéro camerounais formaté, opérateur (MTN / Orange) détecté automatiquement et versement à compléter
    plus tard si besoin ;
  - accueil de la boutique : carte d'identité, liste « Premiers pas », état de l'encaissement ;
  - compte de versement Mobile Money lisible par le bureau seul et modifiable **uniquement** par le
    propriétaire (un trésorier ne peut pas détourner les versements) ;
  - catalogue (prix, nombre d'échéances de 1 à 52, périodicité hebdomadaire / mensuelle, mise en vente ou
    retrait), visibilité sur le marché, commandes à traiter, en cours et terminées ;
  - statistiques : encaissé du mois et écart avec le mois précédent, encours, clients, histogramme sur
    6 mois (dans l'application / hors application) avec son tableau de valeurs, meilleurs produits.
- **Marché — acheter à crédit sans gérer de tontine** : accessible depuis l'accueil (« Acheter à crédit »)
  et « Mes groupes ». Le parcours complet :
  1. parcourir les boutiques et leurs produits, voir le plan (« 6 × 40 000 FCFA par mois ») ;
  2. demander l'achat : aperçu de l'échéancier, nom et téléphone ; rien n'est prélevé à ce stade ;
  3. la boutique accepte (l'échéancier démarre ce jour-là) ou refuse avec un motif ; le client peut retirer
     sa demande tant qu'elle n'est pas traitée ;
  4. le client paie à son rythme, chaque échéance ou plus :
     - **dans l'application (recommandé)** : Mobile Money, opérateur détecté depuis le numéro, argent placé
       **sous séquestre** — la boutique ne le reçoit qu'à la confirmation de la remise ;
     - **hors application** : espèces ou transfert direct, avec date et **preuve photo obligatoire** ; la
       boutique confirme ou conteste ;
  5. une fois soldé, la boutique remet l'article ; le client confirme la réception, ce qui libère le
     séquestre. Sans réponse 7 jours après la remise, la boutique peut le libérer elle-même ;
  6. à tout moment après acceptation, le client peut signaler un problème : le séquestre est gelé jusqu'à ce
     qu'il le lève. Une commande annulée par la boutique rembourse ce qui était sous séquestre.
  « Mes achats » résume le reste à payer, la prochaine échéance, le total versé et la part sous séquestre.
- **Données de démonstration** (projet dev uniquement) : « Charger les données de démo » dans « Mes groupes ».
  Crée autour du compte connecté :
  - 8 boutiques (une par catégorie) tenues par 4 commerçants fictifs, avec leurs produits ;
  - côté client, une commande dans chaque état (demandée, en cours avec paiements dans et hors application,
    soldée, livrée, refusée, en litige) ;
  - côté commerçant, sa boutique, ses produits, des demandes à traiter, un paiement à confirmer, une remise à
    signaler et six mois d'historique pour les statistiques ;
  - deux tontines : l'une qu'il administre, l'autre dont il est membre et bénéficiaire du tour en cours.
  Relancer remplace les seules données de démo (comptes `@demo.djanguibook.test`) ; les vraies données du
  compte restent.
- **États soignés** : chargement, vide, erreur et succès sur toutes les listes, messages de confirmation après
  chaque action, bandeau « DEV » sur les versions de développement.

## Technologies et packages utilisés
- **Flutter / Dart** (SDK ^3.12.2)
- **flutter_riverpod** — gestion d'état (Provider, StreamProvider, FutureProvider, AsyncNotifier)
- **go_router** — navigation déclarative avec gardes de route réactives (session, groupe affiché, nature du
  groupe et rôle)
- **Supabase** (`supabase_flutter`) — authentification, base Postgres avec RLS, fonctions SQL (RPC), temps
  réel, stockage privé des preuves et Edge Function d'e-mails d'invitation (Deno) ; `google_sign_in` et
  `sign_in_with_apple` pour les connexions externes
- **flutter_localizations / gen-l10n** — interface bilingue (`lib/l10n/app_fr.arb`, `app_en.arb`)
- **image_picker** + **flutter_image_compress** — capture et compression des preuves de paiement
- **intl** — formatage des montants et des dates ; **shared_preferences** — langue choisie ; **uuid**
- **flutter_launcher_icons** — génération de l'icône de l'application
- **flutter_test** et **pgTAP** — tests unitaires, de widgets et de la base de données

## Architecture
Le code applicatif (`lib/`) suit une architecture en couches par fonctionnalité :

```
lib/
  app/          # point d'entrée, thème (couleurs, espacements, typographie, mouvement), routeur et ses gardes
  core/         # erreurs applicatives partagées
  domain/       # entités, règles métier et services purs (aucune dépendance Flutter ni Supabase)
  data/         # repositories Supabase (implémentent les interfaces), conversions, services d'auth
  l10n/         # textes FR/EN et libellés traduits des notions du domaine
  features/     # un dossier par fonctionnalité :
    onboarding/       # présentation de l'app au premier lancement
    auth/             # inscription, connexion, choix du parcours, session
    groupes/          # groupes multiples : liste, choix du groupe affiché
    tontine/          # création/réglages de la tontine, tableau de bord
    membres/          # gestion des membres et des parts
    echeancier/       # génération et réorganisation des tours
    cotisations/      # saisie des cotisations et traitement des déclarations
    espace_membre/    # espace personnel du membre
    boutique/         # ouverture d'une boutique, accueil, compte de versement
    marche/           # marché, achats à crédit, séquestre, catalogue, commandes et statistiques
    # chaque dossier contient application/ (providers, controllers) et presentation/ (pages, widgets)
  shared/       # widgets partagés (assistant en étapes, tuiles, champs, monogrammes, messages flash)

supabase/
  migrations/   # schéma, RLS et fonctions SQL — source de vérité du backend
  functions/    # Edge Functions (Deno) et leurs tests : send-invitation-email,
                #   marketplace-escrow (paiement, libération, annulation du séquestre),
                #   seed-demo (données de démonstration, dev seulement)
  tests/        # tests pgTAP (database/), aides (bootstrap/) et run_dev.sh
  deploy.sh     # déploiement sur le projet dev ou prod
env/            # paramètres de build par environnement (*.json ignorés par git)
```

## Environnements
Deux projets Supabase **en ligne**, aucune pile locale (ni Docker, ni `supabase start`) : les données de test
ne se mélangent jamais à celles des utilisateurs.

| | Développement | Production |
| --- | --- | --- |
| Projet Supabase | `cjrnlzopcnawbxpoudcn` (projet existant) | nouveau projet, créé pour la publication |
| Fichier de build | `env/dev.json` | `env/prod.json` |
| `APP_ENV` | `dev` — bandeau « DEV » rouge dans l'app | `prod` — aucun bandeau |
| Confirmation d'e-mail à l'inscription | désactivée : retour direct à la connexion | exigée (lien reçu par e-mail) |
| E-mails d'invitation | simulés (`EMAILS_SIMULES=true`) | envoyés par SMTP |
| Paiements dans l'application (séquestre) | simulés (`PAIEMENTS_SIMULES=true`) : aucun argent ne circule | indisponibles tant que le fournisseur Mobile Money n'est pas branché : l'app propose le paiement hors application |
| Données de démonstration | `seed-demo` déployée, activée par `DEMO_SEED_ENABLED=true` | **jamais** : fonction non déployée, bouton masqué |
| Tests d'intégration | oui (`supabase/tests/run_dev.sh`) | **jamais** |
| Déploiement | `supabase/deploy.sh dev` | `supabase/deploy.sh prod` (après dev) |

Chaque fichier `env/<env>.json` contient `APP_ENV`, `SUPABASE_URL`, `SUPABASE_ANON_KEY` (clé publique
`anon` / « publishable » : elle n'ouvre rien d'elle-même, toutes les tables sont protégées par la RLS) et
`GOOGLE_SERVER_CLIENT_ID` (connexion Google, facultatif). Les modèles versionnés sont
`env/dev.json.example` et `env/prod.json.example`. Ne jamais y mettre une clé secrète (`sb_secret_…`).

## Prérequis
- Flutter (canal stable, Dart ^3.12.2), Android Studio et/ou Xcode 26 pour iOS
- Node.js (pour `npx -y supabase@3`, la CLI Supabase) — la première fois : `npx -y supabase@3 login`
- Facultatif : Deno 2 (tests des Edge Functions), `psql` et `pg_prove` (tests pgTAP)

## Lancer le projet en développement
1. Installer les dépendances :
   ```
   flutter pub get
   ```
2. Créer `env/dev.json` à partir du modèle, puis y mettre l'URL et la clé publique du projet dev
   (tableau de bord Supabase → **Project Settings → API Keys**) :
   ```
   cp env/dev.json.example env/dev.json
   ```
3. Mettre le backend dev à jour (à refaire après chaque nouvelle migration ou modification de fonction) :
   ```
   supabase/deploy.sh dev
   ```
4. Lancer l'application sur un émulateur ou un téléphone :
   ```
   flutter run --dart-define-from-file=env/dev.json
   ```
   Dans VS Code : configuration **« DjanguiBook (développement) »** (F5). Le bandeau « DEV » confirme qu'on
   travaille sur les données de test.

Première configuration du projet dev (déjà faite pour `cjrnlzopcnawbxpoudcn`) : voir
[Configuration d'un projet Supabase](#configuration-dun-projet-supabase).

## Lancer le projet en production
La production est un **projet Supabase distinct**. Une modification n'y arrive qu'après avoir tourné en dev.
1. Créer un nouveau projet sur [supabase.com](https://supabase.com) (région proche des utilisateurs), puis
   le configurer comme décrit dans [Configuration d'un projet Supabase](#configuration-dun-projet-supabase)
   — avec un vrai SMTP et **sans** `EMAILS_SIMULES`.
2. Créer `env/prod.json` avec l'URL et la clé publique du projet de production (`APP_ENV` reste `prod`) :
   ```
   cp env/prod.json.example env/prod.json
   ```
3. Déployer schéma et fonctions (le script demande de retaper le ref du projet et refuse si dev et prod
   désignent le même projet) :
   ```
   supabase/deploy.sh prod
   ```
4. Vérifier l'application en mode release contre la production (aucun bandeau) :
   ```
   flutter run --release --dart-define-from-file=env/prod.json
   ```
   Dans VS Code : configuration **« DjanguiBook (production) »**.
5. Construire les versions publiées — **toujours** avec `env/prod.json` :
   - Android (AAB pour le Play Store) : renseigner `android/key.properties` (modèle :
     `android/key.properties.example`), puis
     `flutter build appbundle --release --dart-define-from-file=env/prod.json`
   - iOS : `flutter build ipa --release --dart-define-from-file=env/prod.json`

Après un `deploy.sh prod`, la CLI reste liée au projet de production : relancer `supabase/deploy.sh dev`
pour revenir au développement.

## Version web (Vercel)
La version web sert surtout les **liens de paiement** envoyés par WhatsApp (`/p/<jeton>`) : un client sans
l'application y lit son plan, accepte les conditions et paie par Mobile Money. Le reste de l'application y
fonctionne aussi (navigateur d'ordinateur : colonne centrée de 720 px, défilement à la souris).

- Adresse : `https://djanguibook.vercel.app` (passée au build par `APP_WEB_URL`, utilisée pour fabriquer les
  liens partagés). Elle figure dans `site_url` et les URL de redirection de `supabase/config.toml`.
- Backend : le build web pointe sur le projet **dev** (bandeau « DEV », paiements simulés) tant que la
  production n'existe pas ; `scripts/deploy_web.sh prod` le basculera.
- Déployer à la main (une fois : `npx -y vercel@latest login`) :
  ```
  scripts/deploy_web.sh dev            # build + mise en ligne en production Vercel
  scripts/deploy_web.sh dev --preview  # adresse de prévisualisation
  ```
- En continu : `.github/workflows/web.yml` déploie à chaque push sur `develop`. Secrets du dépôt :
  `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID` (dans `.vercel/project.json` après le premier
  déploiement), `DEV_SUPABASE_URL`, `DEV_SUPABASE_ANON_KEY` et, facultatif, `GOOGLE_SERVER_CLIENT_ID`.
- `web/vercel.json` (copié dans `build/web`) : réécriture de toutes les routes vers `index.html` (adresses
  sans `#`), en-têtes de sécurité, cache long pour les ressources versionnées.

## Plateformes
| | Android | iOS | Web |
| --- | --- | --- | --- |
| Dialogues de confirmation | Material | Cupertino (`CupertinoAlertDialog`) | Material |
| Cases à cocher, interrupteurs | Material | natifs iOS (`.adaptive`) | Material |
| Photos (preuve, produit, remise) | appareil photo ou galerie, compressées | idem | fichier, sans recompression si le navigateur ne le permet pas |
| WhatsApp, appel, lien | `<queries>` déclarées dans `AndroidManifest.xml` | `LSApplicationQueriesSchemes` | nouvel onglet (`wa.me`) |
| Reçus et relevés PDF | feuille de partage | feuille de partage | téléchargement |
| Premier contact | découverte en trois écrans | découverte en trois écrans | page d'accueil publique (`/`) |
| Transition entre écrans | retour prédictif | glissement Cupertino | fondu avec légère montée |

La mise en page suit la largeur de la fenêtre (`lib/shared/layout/`), quelle que soit la plateforme :

| Largeur | Navigation | Contenu |
| --- | --- | --- |
| < 600 (téléphone) | barre flottante en bas, sur les écrans de premier niveau | une colonne |
| 600–1024 (tablette) | rail à gauche | tableaux de bord en deux colonnes dès 900 px |
| ≥ 1024 (ordinateur, web) | barre latérale : groupe affiché, sections, compte | tableaux de bord et grilles sur plusieurs colonnes ; listes et formulaires dans une feuille centrée ; feuilles d'action en boîte de dialogue ; connexion en écran partagé ; lien de paiement en caisse à deux colonnes |

## Configuration d'un projet Supabase
À faire une fois par projet (dev et prod).
1. Tableau de bord → **Authentication** :
   - **URL Configuration** : ajouter `djanguibook://login-callback` aux URL de redirection ;
   - **Providers** : activer Google (ID client « Web ») et Apple si besoin ;
   - **SMTP** (production) : brancher un SMTP externe (ex. Brevo) — l'envoi intégré est limité à quelques
     e-mails par heure.
2. Réglages, schéma et Edge Function : `supabase/deploy.sh dev|prod` (`config push` applique
   `supabase/config.toml`, avec les surcharges `[remotes.dev]` sur le projet de développement —
   dont la confirmation d'e-mail désactivée —, puis `db push` et `functions deploy`).
3. E-mails d'invitation. Quand le bureau ajoute un membre avec une adresse e-mail, l'Edge Function
   `send-invitation-email` lui envoie son code et la marche à suivre (en français ou en anglais). Le
   résultat est suivi dans `invitation_deliveries`, lisible par le bureau seul.
   - Secrets de la fonction (`<ref>` = identifiant du projet visé) :
     ```
     # production
     npx -y supabase@3 secrets set --remote=<ref> INVITATION_WEBHOOK_SECRET=<aléatoire> \
       SMTP_HOST=smtp-relay.brevo.com SMTP_PORT=587 SMTP_USER=<...> SMTP_PASS=<...> \
       MAIL_EXPEDITEUR="DjanguiBook <no-reply@...>"        # + LIEN_APPLICATION une fois l'app publiée
     # développement : rien ne part chez de vraies personnes, l'envoi est consigné « simulé »
     npx -y supabase@3 secrets set --remote=<ref> INVITATION_WEBHOOK_SECRET=<aléatoire> EMAILS_SIMULES=true
     ```
   - Brancher le déclencheur `group_invitations_send_email` : dans **SQL Editor**, une seule fois,
     ```sql
     select vault.create_secret('https://<ref>.supabase.co/functions/v1/send-invitation-email', 'invitation_webhook_url');
     select vault.create_secret('<le même secret>', 'invitation_webhook_secret');
     ```
     Aucun Database Webhook à créer : la base appelle la fonction via `pg_net`. Sans SMTP ni simulation,
     l'envoi est consigné en échec avec un message invitant à partager le code autrement.
4. Marché et séquestre (`marketplace-escrow`). Toute écriture passe par des fonctions SQL `security definer`
   qui verrouillent la commande ; un paiement dans l'application porte une clé d'idempotence (un double
   appui ne débite pas deux fois). Secrets :
   ```
   # développement : paiements simulés et données de démonstration
   npx -y supabase@3 secrets set --remote=<ref> PAIEMENTS_SIMULES=true DEMO_SEED_ENABLED=true
   # production : aucun de ces deux secrets. Sans fournisseur branché, la fonction répond
   # `provider_not_configured` et l'app bascule sur le paiement hors application.
   # Fournisseur réel (MeSomb), production seulement :
   npx -y supabase@3 secrets set --remote=<ref> MESOMB_APPLICATION_KEY=<...> MESOMB_ACCESS_KEY=<...> MESOMB_SECRET_KEY=<...>
   ```
5. Tâches planifiées (`pg_cron`, activé par les migrations). Chaque jour à 7 h (Douala) : pénalités de
   retard et rappels d'échéance (boîte de réception de l'app). Toutes les 10 minutes : réconciliation des
   paiements restés « en cours » chez le fournisseur, par l'Edge Function `reconcile`. Elle a besoin de son
   adresse et de la clé secrète du projet, à ranger une fois dans le Vault (**SQL Editor**) :
   ```sql
   select vault.create_secret('https://<ref>.supabase.co/functions/v1/reconcile', 'reconcile_url');
   select vault.create_secret('<clé sb_secret_… du projet>', 'supabase_secret_key');
   ```
   Sans ces deux secrets, la réconciliation planifiée ne fait rien (le reste fonctionne).

## Tests
```
flutter analyze
flutter test                                      # domaine, contrôleurs, écrans, routeur
(cd supabase/functions && deno test tests/*.ts)   # e-mails, séquestre, données de démo (Deno)
SUPABASE_DB_URL=... SUPABASE_SECRET_KEY=... supabase/tests/run_dev.sh
                                                  # contre le projet DEV : pgTAP, repositories, Edge Functions
```
`run_dev.sh` lit l'URL et la clé publique dans `env/dev.json` et **refuse de tourner** si la cible est le
projet de production. `SUPABASE_DB_URL` est la chaîne « Session pooler » du projet dev (Dashboard →
**Connect**) et `SUPABASE_SECRET_KEY` sa clé `sb_secret_…` : à passer en variables, jamais dans un fichier
versionné. Les tests pgTAP tournent chacun dans une transaction annulée ; les tests d'intégration créent des
comptes jetables et les suppriment à la fin. Une étape sans ses variables est sautée, pas échouée.
- **Domaine** : calculs de cotisations et pénalités, parts, échéancier, réorganisation, déclarations,
  numéros et opérateurs Mobile Money.
- **Base de données** : chaque règle d'accès (isolation entre groupes, rôles, usurpation impossible,
  invitations, validations atomiques, compte de versement réservé au propriétaire) a son test pgTAP ; pour
  le marché (`07_marketplace`) : catalogue public sans le compte de versement, demande et accord, paiement
  hors application avec preuve, séquestre (versement à la boutique, remboursement à l'annulation), commandes
  invisibles pour un tiers, pas de suppression de compte avec un achat en cours ; `08_marketplace_workflows` :
  vente créée par la boutique et lien de paiement sans compte, espèces avec reçu numéroté, pénalités
  (contestation, décision), rééchelonnement, notifications ; `09_tontine_mobile_money` : cotisation par Mobile
  Money (idempotente, plafonnée à la part), numéro de versement saisi par le membre seul, versement de la
  cagnotte à deux validations.
- **Marché** : plan de paiement (acompte, rééchelonnement), répartition en cas d'abandon, retards, montant
  payable, libération du séquestre, commandes à traiter et statistiques ; lien de paiement public,
  boîte de réception ; chaque écran du parcours client et boutique, y compris le pire cas (320 × 568, texte à
  130 %, noms longs, prix à 8 chiffres, 52 échéances).
- **Intégration** : création, invitation, adhésion, échéancier, déclaration et validation de bout en bout,
  avec des comptes réels contre l'API du projet dev.
- **Interface** : formulaires, tableau de bord, fiche membre, échéancier, groupes, ouverture et accueil de
  boutique (y compris petits écrans), routeur et redirections selon la session, les groupes, la nature du
  groupe et les rôles ; textes vérifiés en français et en anglais.

En CI (`.github/workflows/ci.yml`), `flutter analyze`, `flutter test` et les tests Deno tournent à chaque
pull request ; le job `backend-dev` lance `run_dev.sh` dès que les secrets `DEV_SUPABASE_URL`,
`DEV_SUPABASE_ANON_KEY`, `DEV_SUPABASE_DB_URL`, `DEV_SUPABASE_SECRET_KEY` (et `PROD_SUPABASE_REF`, pour le
garde-fou) sont configurés dans le dépôt.

Le plan de route complet (monétisation, paiements Mobile Money, notifications, publication, module Caisse)
est dans [`ROADMAP.md`](ROADMAP.md).

## Difficultés rencontrées (version Firebase d'origine)
- **Réactivité de la session utilisateur** : la session applicative devait refléter non seulement les
  changements Firebase Auth, mais aussi l'apparition du profil Firestore juste après avoir rejoint une
  tontine (sans nouvel événement d'authentification) — résolu par un flux combiné qui re-souscrit au profil à
  chaque changement d'utilisateur.
- **Règle de sécurité Firestore avec champ absent** : la réclamation d'un membre invité échouait
  systématiquement à cause d'un accès direct à un champ (`uid`) absent du document plutôt que nul, un piège
  classique du langage des règles Firestore (résolu avec `resource.data.get('uid', null)`).
- **Course entre navigation et propagation d'état** : naviguer immédiatement après une écriture Firestore
  pouvait rediriger l'utilisateur vers le mauvais écran avant que l'état réactif (session, tontine courante)
  n'ait eu le temps de se mettre à jour — résolu en attendant explicitement la propagation avant de naviguer.
- **Cohabitation des rôles admin/membre sur les mêmes écrans** : ouvrir les écrans de l'administratrice aux
  membres en lecture seule sans dupliquer les pages a demandé un provider dédié (`isAdminProvider`) consulté
  par chaque écran pour masquer ses actions réservées.

## Auteur
Patricia Tchuinteu ([ngounou-tp](https://github.com/ngounou-tp))
