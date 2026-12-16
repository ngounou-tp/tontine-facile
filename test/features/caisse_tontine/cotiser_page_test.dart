import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/caisse_tontine.dart';
import 'package:tontinefacile/domain/entities/membre.dart';
import 'package:tontinefacile/domain/entities/nom.dart';
import 'package:tontinefacile/domain/entities/part.dart';
import 'package:tontinefacile/domain/entities/profil.dart';
import 'package:tontinefacile/domain/entities/session.dart';
import 'package:tontinefacile/domain/entities/tontine.dart';
import 'package:tontinefacile/domain/entities/tour.dart';
import 'package:tontinefacile/domain/enums/mode_parts.dart';
import 'package:tontinefacile/domain/enums/regle_penalite.dart';
import 'package:tontinefacile/domain/enums/statut_tour.dart';
import 'package:tontinefacile/domain/value_objects/regle_periodicite.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/caisse_tontine/application/caisse_providers.dart';
import 'package:tontinefacile/features/caisse_tontine/presentation/pages/cotiser_page.dart';
import 'package:tontinefacile/features/caisse_tontine/presentation/widgets/carte_ma_cotisation.dart';
import 'package:tontinefacile/features/tontine/application/tontine_providers.dart';

import '../../support/fakes.dart' show FakeCaisseTontineRepository, FakeTontineRepository;

/// Payer sa cotisation dans l'application : visible dès l'accueil, trois
/// temps annoncés, la validation sur le téléphone suivie en direct, puis la
/// cotisation confirmée.
void main() {
  late FakeTontineRepository tontines;
  late FakeCaisseTontineRepository caisse;

  setUp(() {
    tontines = FakeTontineRepository();
    caisse = FakeCaisseTontineRepository();
    tontines.saved['t-1'] = Tontine(
      id: 't-1',
      nom: 'Cercle des amies',
      adminUid: 'admin-uid',
      montantParNom: 25000,
      nombreDeNoms: 2,
      datePremiereEcheance: DateTime(2026, 1, 10),
      periodicite: ReglePeriodicite.tousLesNJours(7),
      reglePenalite: ReglePenalite.aucune,
      delaiGraceJours: 0,
      valeurPenalite: null,
      modeParts: ModeParts.montantFixe,
    );
    tontines.membres['m-1'] = const Membre(id: 'm-1', nomComplet: 'Rose Domche', uid: 'uid-1');
    tontines.noms['n-1'] = const Nom(id: 'n-1', position: 1, libelle: 'Nom 1', parts: [Part(membreId: 'm-1', fraction: 1)]);
    tontines.tours['tour-1'] = Tour(id: 'tour-1', nomId: 'n-1', position: 1, datePrevue: DateTime.now(), statut: StatutTour.enCours);
  });

  Future<GoRouter> pump(WidgetTester tester, String depart) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: depart,
      routes: [
        GoRoute(path: '/accueil', builder: (_, _) => const Scaffold(body: CarteMaCotisation())),
        GoRoute(path: '/cotiser/:nomId', builder: (_, etat) => CotiserPage(nomId: etat.pathParameters['nomId']!)),
        GoRoute(path: '/espace-membre/declarer/:nomId', builder: (_, _) => const Text('DECLARER_PAGE')),
        GoRoute(path: '/espace-membre', builder: (_, _) => const Text('ESPACE_MEMBRE')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tontineRepositoryProvider.overrideWithValue(tontines),
          caisseTontineRepositoryProvider.overrideWithValue(caisse),
          currentTontineIdProvider.overrideWithValue('t-1'),
          sessionProvider.overrideWith(
            (ref) => Stream.value(const Session(
              utilisateur: AppUser(uid: 'uid-1'),
              profil: Profil(uid: 'uid-1', tontineId: 't-1', membreId: 'm-1'),
            )),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> saisirEtPayer(WidgetTester tester, String numero) async {
    expect(find.text('Votre part du tour 1'), findsOneWidget);
    expect(find.text('Validez sur le téléphone'), findsOneWidget, reason: 'les trois temps sont annoncés');
    await tester.enterText(find.byType(TextField).at(1), numero);
    await tester.pumpAndSettle();
    final bouton = find.textContaining('Payer 25');
    await tester.ensureVisible(bouton);
    await tester.tap(bouton);
    // Pas de pumpAndSettle : l'indicateur d'attente tourne sans fin et le
    // suivi avancerait tout seul.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets("l'accueil montre ce qui reste à payer et mène au paiement", (tester) async {
    final router = await pump(tester, '/accueil');
    expect(find.text('Ma cotisation'), findsOneWidget);
    expect(find.textContaining('à payer pour le tour 1'), findsOneWidget);
    await tester.tap(find.text('Payer ma cotisation'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/cotiser/n-1');
  });

  testWidgets('paiement confirmé tout de suite : écran de réussite', (tester) async {
    await pump(tester, '/cotiser/n-1');
    await saisirEtPayer(tester, '677123456');
    await tester.pumpAndSettle();
    expect(caisse.appels, ['cotiser:n-1:25000']);
    expect(find.text('Cotisation payée'), findsOneWidget);
    expect(find.text('Validée d’office et ajoutée à la cagnotte du tour 1.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('validation sur le téléphone : suivie en direct, puis confirmée', (tester) async {
    caisse
      ..paiementEnAttente = true
      ..suivis
          .replaceRange(0, 1, [StatutSuiviPaiement.enCours, StatutSuiviPaiement.reussi]);
    await pump(tester, '/cotiser/n-1');
    await saisirEtPayer(tester, '677123456');

    expect(find.text('Validez sur votre téléphone'), findsOneWidget);
    expect(find.textContaining('*126#'), findsOneWidget, reason: 'code MTN pour retrouver la demande');

    await tester.pump(CotiserPage.intervalleSuivi);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Validez sur votre téléphone'), findsOneWidget, reason: 'pas encore validé');

    await tester.pump(CotiserPage.intervalleSuivi);
    await tester.pumpAndSettle();
    expect(caisse.appels, ['cotiser:n-1:25000', 'suivre', 'suivre']);
    expect(find.text('Cotisation payée'), findsOneWidget);
  });

  testWidgets('refusé sur le téléphone : on peut réessayer ou déclarer autrement', (tester) async {
    caisse
      ..paiementEnAttente = true
      ..suivis.replaceRange(0, 1, [StatutSuiviPaiement.echoue]);
    await pump(tester, '/cotiser/n-1');
    await saisirEtPayer(tester, '655123456');
    await tester.pump(CotiserPage.intervalleSuivi);
    await tester.pumpAndSettle();

    expect(find.text('Paiement non abouti'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Votre part du tour 1'), findsOneWidget);
  });
}
