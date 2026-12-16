import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/session.dart';
import '../domain/entities/tontine.dart';
import '../features/accueil_public/presentation/pages/racine_page.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/application/auth_providers.dart';
import '../features/auth/presentation/pages/choix_parcours_page.dart';
import '../features/auth/presentation/pages/connexion_page.dart';
import '../features/auth/presentation/pages/inscription_page.dart';
import '../features/auth/presentation/pages/nouveau_mot_de_passe_page.dart';
import '../features/auth/presentation/pages/rejoindre_tontine_page.dart';
import '../features/auth/presentation/pages/verify_email_page.dart';
import '../features/caisse_tontine/presentation/pages/cagnotte_page.dart';
import '../features/caisse_tontine/presentation/pages/cotiser_page.dart';
import '../features/boutique/presentation/pages/boutique_home_page.dart';
import '../features/boutique/presentation/pages/creer_boutique_page.dart';
import '../features/boutique/presentation/pages/versement_page.dart';
import '../features/cotisations/presentation/pages/declarations_en_attente_page.dart';
import '../features/cotisations/presentation/pages/detail_declaration_page.dart';
import '../features/cotisations/presentation/pages/saisir_cotisation_page.dart';
import '../features/echeancier/presentation/pages/echeancier_page.dart';
import '../features/espace_membre/presentation/pages/declarer_paiement_page.dart';
import '../features/espace_membre/presentation/pages/espace_membre_page.dart';
import '../features/membres/presentation/pages/ajouter_membre_page.dart';
import '../features/membres/presentation/pages/attribuer_nom_page.dart';
import '../features/membres/presentation/pages/fiche_membre_page.dart';
import '../features/membres/presentation/pages/membres_page.dart';
import '../features/onboarding/application/onboarding_provider.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/groupes/presentation/pages/mes_groupes_page.dart';
import '../features/marche/presentation/pages/achat_page.dart';
import '../features/marche/presentation/pages/boutique_marche_page.dart';
import '../features/marche/presentation/pages/commande_boutique_page.dart';
import '../features/marche/presentation/pages/commandes_boutique_page.dart';
import '../features/marche/presentation/pages/demande_achat_page.dart';
import '../features/marche/presentation/pages/lien_paiement_page.dart';
import '../features/marche/presentation/pages/marche_page.dart';
import '../features/marche/presentation/pages/mes_achats_page.dart';
import '../features/marche/presentation/pages/paiements_page.dart';
import '../features/legal/presentation/pages/page_legale.dart';
import '../features/marche/presentation/pages/payer_achat_page.dart';
import '../features/marche/presentation/pages/produit_form_page.dart';
import '../features/marche/presentation/pages/produits_boutique_page.dart';
import '../features/marche/presentation/pages/statistiques_boutique_page.dart';
import '../features/marche/presentation/pages/vendre_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/tontine/presentation/pages/creer_tontine_page.dart';
import '../features/tontine/presentation/pages/home_page.dart';
import '../features/tontine/presentation/pages/modifier_tontine_page.dart';
import '../features/tontine/presentation/pages/reglages_page.dart';
import '../shared/layout/coque_adaptative.dart';

/// Fournit le routeur réactif à l'état Firebase et au profil Firestore.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRouter.rootPath,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => AppRouter.redirect(ref, state),
    routes: AppRouter.routes,
    // Adresse inconnue (lien abîmé, page déplacée) : page de la marque.
    errorBuilder: (_, _) => const PageIntrouvable(),
  );
});

abstract final class AppRouter {
  static const rootPath = '/';
  static const onboardingPath = '/decouvrir';
  static const connexionPath = '/connexion';
  static const inscriptionPath = '/inscription';
  static const rejoindrePath = '/rejoindre';
  static const verifyEmailPath = '/verifier-email';
  static const choixPath = '/bienvenue';
  static const creerTontinePath = '/creer-tontine';
  static const creerBoutiquePath = '/creer-boutique';
  static const boutiquePath = '/boutique';
  static const versementPath = '$boutiquePath/versement';
  static const accueilPath = '/accueil';
  static const espaceMembrePath = '/espace-membre';
  static const membresPath = '/membres';
  static const echeancierPath = '/echeancier';
  static const reglagesPath = '/reglages';
  static const cotisationsPath = '/cotisations';
  static const declarationsPath = '/declarations';
  static const groupesPath = '/groupes';
  static const nouveauMotDePassePath = '/nouveau-mot-de-passe';
  static const confidentialitePath = '/confidentialite';
  static const conditionsPath = '/conditions';

  // Marché : ouvert à tout compte connecté, avec ou sans groupe.
  static const marchePath = '/marche';
  static String boutiqueMarchePath(String boutiqueId) => '$marchePath/boutiques/$boutiqueId';
  static String demandeAchatPath(String boutiqueId, String produitId) =>
      '${boutiqueMarchePath(boutiqueId)}/produits/$produitId';
  static const achatsPath = '/achats';
  /// Avant `achatPath` dans les routes : « paiements » n'est pas un achat.
  static const mesPaiementsPath = '$achatsPath/paiements';
  static String achatPath(String commandeId) => '$achatsPath/$commandeId';
  static String payerAchatPath(String commandeId) => '${achatPath(commandeId)}/payer';

  // Vente à crédit, côté boutique (bureau seulement).
  static const produitsBoutiquePath = '$boutiquePath/produits';
  static const nouveauProduitPath = '$produitsBoutiquePath/nouveau';
  static String produitPath(String produitId) => '$produitsBoutiquePath/$produitId';
  static const commandesBoutiquePath = '$boutiquePath/commandes';
  static const paiementsBoutiquePath = '$boutiquePath/paiements';
  static String commandeBoutiquePath(String commandeId) => '$commandesBoutiquePath/$commandeId';
  static const statistiquesBoutiquePath = '$boutiquePath/statistiques';
  static const nouvelleVentePath = '$commandesBoutiquePath/nouvelle';

  /// Lien de paiement public (client avec ou sans compte, sur le web).
  static const lienPaiementRacine = '/p';
  static String lienPaiementPath(String jeton) => '$lienPaiementRacine/$jeton';

  /// Boîte de réception : tout compte connecté.
  static const notificationsPath = '/notifications';

  // Argent de la tontine passé par l'application.
  static const cagnottePath = '/cagnotte';
  static String cotiserPath(String nomId) => '/cotiser/$nomId';

  static final routes = <RouteBase>[
    GoRoute(
      path: rootPath,
      builder: (_, _) => const RacinePage(),
    ),
    GoRoute(
      path: onboardingPath,
      name: 'decouvrir',
      builder: (_, _) => const OnboardingPage(),
    ),
    GoRoute(
      path: connexionPath,
      name: 'connexion',
      builder: (_, state) => ConnexionPage(email: state.extra as String?),
    ),
    GoRoute(
      path: inscriptionPath,
      name: 'inscription',
      builder: (_, state) => InscriptionPage(codeInvitation: state.extra as String?),
    ),
    GoRoute(
      path: rejoindrePath,
      name: 'rejoindre',
      builder: (_, _) => const RejoindreTontinePage(),
    ),
    GoRoute(
      path: verifyEmailPath,
      name: 'verifier-email',
      builder: (_, state) => VerifyEmailPage(email: state.extra as String?),
    ),
    GoRoute(
      path: choixPath,
      name: 'bienvenue',
      builder: (_, _) => const ChoixParcoursPage(),
    ),
    GoRoute(
      path: creerTontinePath,
      name: 'creer-tontine',
      builder: (_, _) => const CreerTontinePage(),
    ),
    GoRoute(
      path: creerBoutiquePath,
      name: 'creer-boutique',
      builder: (_, _) => const CreerBoutiquePage(),
    ),
    GoRoute(
      path: '$lienPaiementRacine/:jeton',
      name: 'lien-paiement',
      builder: (_, state) => LienPaiementPage(jeton: state.pathParameters['jeton']!),
    ),
    GoRoute(
      path: nouveauMotDePassePath,
      name: 'nouveau-mot-de-passe',
      builder: (_, _) => const NouveauMotDePassePage(),
    ),
    GoRoute(
      path: confidentialitePath,
      name: 'confidentialite',
      builder: (_, _) => const PageLegale(document: DocumentLegal.confidentialite),
    ),
    GoRoute(
      path: conditionsPath,
      name: 'conditions',
      builder: (_, _) => const PageLegale(document: DocumentLegal.conditions),
    ),
    // Écrans de l'application connectée : la coque pose la navigation
    // propre à chaque plateforme (barre flottante, rail, barre latérale).
    ShellRoute(
      builder: (_, state, child) => CoqueAdaptative(emplacement: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: boutiquePath,
          name: 'boutique',
          builder: (_, _) => const BoutiqueHomePage(),
        ),
        GoRoute(
          path: versementPath,
          name: 'versement',
          builder: (_, _) => const VersementPage(),
        ),
        GoRoute(
          path: produitsBoutiquePath,
          name: 'produits-boutique',
          builder: (_, _) => const ProduitsBoutiquePage(),
        ),
        GoRoute(
          path: nouveauProduitPath,
          name: 'nouveau-produit',
          builder: (_, _) => const ProduitFormPage(),
        ),
        GoRoute(
          path: '$produitsBoutiquePath/:produitId',
          name: 'produit',
          builder: (_, state) => ProduitFormPage(produitId: state.pathParameters['produitId']),
        ),
        GoRoute(
          path: commandesBoutiquePath,
          name: 'commandes-boutique',
          builder: (_, _) => const CommandesBoutiquePage(),
        ),
        GoRoute(
          path: paiementsBoutiquePath,
          name: 'paiements-boutique',
          builder: (_, _) => const PaiementsPage(boutique: true),
        ),
        GoRoute(
          path: nouvelleVentePath,
          name: 'nouvelle-vente',
          builder: (_, _) => const VendrePage(),
        ),
        GoRoute(
          path: '$commandesBoutiquePath/:commandeId',
          name: 'commande-boutique',
          builder: (_, state) => CommandeBoutiquePage(commandeId: state.pathParameters['commandeId']!),
        ),
        GoRoute(
          path: statistiquesBoutiquePath,
          name: 'statistiques-boutique',
          builder: (_, _) => const StatistiquesBoutiquePage(),
        ),
        GoRoute(
          path: marchePath,
          name: 'marche',
          builder: (_, _) => const MarchePage(),
        ),
        GoRoute(
          path: '$marchePath/boutiques/:boutiqueId',
          name: 'boutique-marche',
          builder: (_, state) => BoutiqueMarchePage(boutiqueId: state.pathParameters['boutiqueId']!),
        ),
        GoRoute(
          path: '$marchePath/boutiques/:boutiqueId/produits/:produitId',
          name: 'demande-achat',
          builder: (_, state) => DemandeAchatPage(
            boutiqueId: state.pathParameters['boutiqueId']!,
            produitId: state.pathParameters['produitId']!,
          ),
        ),
        GoRoute(
          path: achatsPath,
          name: 'achats',
          builder: (_, _) => const MesAchatsPage(),
        ),
        GoRoute(
          path: mesPaiementsPath,
          name: 'mes-paiements',
          builder: (_, _) => const PaiementsPage(boutique: false),
        ),
        GoRoute(
          path: '$achatsPath/:commandeId',
          name: 'achat',
          builder: (_, state) => AchatPage(commandeId: state.pathParameters['commandeId']!),
        ),
        GoRoute(
          path: '$achatsPath/:commandeId/payer',
          name: 'payer-achat',
          builder: (_, state) => PayerAchatPage(commandeId: state.pathParameters['commandeId']!),
        ),
        GoRoute(
          path: notificationsPath,
          name: 'notifications',
          builder: (_, _) => const NotificationsPage(),
        ),
        GoRoute(
          path: cagnottePath,
          name: 'cagnotte',
          builder: (_, _) => const CagnottePage(),
        ),
        GoRoute(
          path: '/cotiser/:nomId',
          name: 'cotiser',
          builder: (_, state) => CotiserPage(nomId: state.pathParameters['nomId']!),
        ),
        GoRoute(
          path: groupesPath,
          name: 'groupes',
          builder: (_, _) => const MesGroupesPage(),
        ),
        GoRoute(
          path: accueilPath,
          name: 'accueil',
          builder: (_, _) => const HomePage(),
        ),
        GoRoute(
          path: espaceMembrePath,
          name: 'espace-membre',
          builder: (_, _) => const EspaceMembrePage(),
        ),
        GoRoute(
          path: '$espaceMembrePath/declarer/:nomId',
          name: 'declarer-paiement',
          builder: (_, state) => DeclarerPaiementPage(nomId: state.pathParameters['nomId']!),
        ),
        GoRoute(
          path: membresPath,
          name: 'membres',
          builder: (_, _) => const MembresPage(),
        ),
        GoRoute(
          path: '$membresPath/ajouter',
          name: 'ajouter-membre',
          builder: (_, _) => const AjouterMembrePage(),
        ),
        GoRoute(
          path: '$membresPath/noms/nouveau',
          name: 'attribuer-nom',
          builder: (_, _) => const AttribuerNomPage(),
        ),
        GoRoute(
          path: '$membresPath/noms/:nomId',
          name: 'modifier-nom',
          builder: (_, state) => AttribuerNomPage(nomId: state.pathParameters['nomId']),
        ),
        GoRoute(
          path: '$membresPath/:membreId',
          name: 'fiche-membre',
          builder: (_, state) => FicheMembrePage(membreId: state.pathParameters['membreId']!),
        ),
        GoRoute(
          path: echeancierPath,
          name: 'echeancier',
          builder: (_, _) => const EcheancierPage(),
        ),
        GoRoute(
          path: reglagesPath,
          name: 'reglages',
          builder: (_, _) => const ReglagesPage(),
        ),
        GoRoute(
          path: '$reglagesPath/tontine',
          name: 'modifier-tontine',
          builder: (_, _) => const ModifierTontinePage(),
        ),
        GoRoute(
          path: '$cotisationsPath/:tourId',
          name: 'cotisations',
          builder: (_, state) => SaisirCotisationPage(tourId: state.pathParameters['tourId']!),
        ),
        GoRoute(
          path: declarationsPath,
          name: 'declarations',
          builder: (_, _) => const DeclarationsEnAttentePage(),
        ),
        GoRoute(
          path: '$declarationsPath/:declarationId',
          name: 'detail-declaration',
          builder: (_, state) =>
              DetailDeclarationPage(declarationId: state.pathParameters['declarationId']!),
        ),
      ],
    ),
  ];

  static String? redirect(Ref ref, GoRouterState state) {
    final location = state.uri.path;

    // Lien de paiement : ouvert à tous, avec ou sans compte, avant même la
    // découverte de l'app (le client arrive d'un message WhatsApp).
    if (location.startsWith('$lienPaiementRacine/')) return null;
    // Textes légaux : lisibles par tous, à tout moment.
    if (location == confidentialitePath || location == conditionsPath) return null;

    final sessionState = ref.read(sessionProvider);

    if (sessionState.isLoading) return null;
    if (sessionState.hasError) return connexionPath;

    final Session? session = sessionState.value;
    if (session == null) {
      // Web : le visiteur arrive sur la page d'accueil publique (ce qu'est
      // l'app, pour qui, comment), jamais sur la découverte en trois écrans
      // pensée pour le premier lancement sur téléphone.
      if (kIsWeb) {
        if (location == onboardingPath) return rootPath;
        return (location == rootPath ||
                _isPublic(location) ||
                location == rejoindrePath ||
                location == verifyEmailPath)
            ? null
            : connexionPath;
      }

      // Premier lancement : la découverte de l'app passe avant tout le
      // reste. Une fois vue (ou passée), elle ne revient plus.
      final onboardingVu = ref.read(onboardingVuProvider);
      if (!onboardingVu) return location == onboardingPath ? null : onboardingPath;
      if (location == onboardingPath) return connexionPath;

      // /rejoindre reste accessible sans compte : on peut y prévisualiser une
      // tontine avant de créer un compte pour la rejoindre.
      return (_isPublic(location) || location == rejoindrePath || location == verifyEmailPath)
          ? null
          : connexionPath;
    }

    // Inscription en cours : la session brièvement ouverte par la création
    // du compte (sans confirmation d'e-mail) est aussitôt refermée ; on
    // reste sur l'écran plutôt que d'y faire clignoter « Bienvenue ».
    if (location == inscriptionPath && ref.read(authControllerProvider).isLoading) return null;

    // Session ouverte par un lien de réinitialisation : choisir le nouveau
    // mot de passe, quel que soit l'état des groupes.
    if (location == nouveauMotDePassePath) return null;

    // Marché et achats : accessibles à tout compte, qu'il gère une tontine,
    // une boutique ou rien du tout (acheteur seulement).
    // Réglages (compte, langue, session) : ouverts à tout compte connecté.
    if (_estMarche(location) || location == notificationsPath || location == reglagesPath) return null;

    // Aucun groupe encore : créer une tontine ou en rejoindre une.
    final profil = session.profil;
    if (profil == null) {
      return _isNoProfileDestination(location) ? null : choixPath;
    }

    // Avec au moins un groupe, on peut toujours en créer ou en rejoindre
    // un autre, et passer de l'un à l'autre.
    if (location == groupesPath ||
        location == creerTontinePath ||
        location == creerBoutiquePath ||
        location == rejoindrePath) {
      return null;
    }

    // Boutique : ses propres écrans, aucun écran de tontine. Le compte de
    // versement n'est modifiable que par le propriétaire (le serveur le
    // refuse aussi).
    final dansBoutique = location == boutiquePath || location.startsWith('$boutiquePath/');
    if (profil.estBoutique) {
      if (location == versementPath && !profil.estProprietaire) return boutiquePath;
      // Catalogue, commandes et chiffres : réservés au bureau de la
      // boutique (le serveur le refuse aussi, RLS).
      if (_estGestionBoutique(location) && !profil.estGestionnaire) return boutiquePath;
      return dansBoutique ? null : boutiquePath;
    }

    final tontineState = ref.read(currentTontineProvider);
    if (tontineState.isLoading) return null;
    if (tontineState.hasError || tontineState.value == null) {
      return groupesPath;
    }

    final accueil = profil.estGestionnaire ? accueilPath : espaceMembrePath;
    if (_isPublic(location) || location == choixPath || location == rootPath ||
        location == verifyEmailPath || dansBoutique) {
      return accueil;
    }

    if (profil.estGestionnaire) {
      // Le bureau n'a pas d'« espace membre » distinct : son accueil le
      // remplace.
      if (location == espaceMembrePath || location.startsWith('$espaceMembrePath/')) {
        return accueilPath;
      }
      return null;
    }

    // Membre : les mêmes sections que le bureau (Accueil, Membres,
    // Échéancier, Réglages, Déclarations) sont ouvertes, mais en lecture
    // seule — chaque écran masque ses propres actions via `isAdminProvider`,
    // et le serveur refuse de toute façon les écritures (RLS). Les écrans de
    // création/édition restent bloqués ici en plus (défense en profondeur).
    if (_isAdminOnlyWriteDestination(location)) return espaceMembrePath;
    return null;
  }

  static bool _isPublic(String location) =>
      location == connexionPath || location == inscriptionPath || location == onboardingPath;

  static bool _estMarche(String location) =>
      location == marchePath ||
      location.startsWith('$marchePath/') ||
      location == achatsPath ||
      location.startsWith('$achatsPath/');

  static bool _estGestionBoutique(String location) => [produitsBoutiquePath, commandesBoutiquePath, statistiquesBoutiquePath]
      .any((racine) => location == racine || location.startsWith('$racine/'));

  static bool _isNoProfileDestination(String location) =>
      location == rejoindrePath ||
      location == creerTontinePath ||
      location == creerBoutiquePath ||
      location == choixPath;

  // `$reglagesPath/tontine` et `$cotisationsPath/` n'y figurent pas :
  // `ModifierTontinePage` et `SaisirCotisationPage` restent accessibles en
  // lecture seule à un membre (voir `isAdminProvider`) — la seconde lui
  // permet de voir qui a déjà contribué à un tour.
  static bool _isAdminOnlyWriteDestination(String location) =>
      location == '$membresPath/ajouter' || location.startsWith('$membresPath/noms/');
}

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<Session?>>(sessionProvider, (_, _) {
      notifyListeners();
    });
    ref.listen<AsyncValue<Tontine?>>(currentTontineProvider, (_, _) {
      notifyListeners();
    });
    ref.listen<bool>(onboardingVuProvider, (_, _) {
      notifyListeners();
    });
  }
}
