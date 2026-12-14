import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/domain/entities/membre.dart';
import 'package:tontinefacile/domain/entities/nom.dart';
import 'package:tontinefacile/domain/entities/part.dart';
import 'package:tontinefacile/domain/entities/tontine.dart';
import 'package:tontinefacile/domain/entities/tour.dart';
import 'package:tontinefacile/domain/enums/statut_tour.dart';
import 'package:tontinefacile/domain/enums/mode_parts.dart';
import 'package:tontinefacile/domain/enums/regle_penalite.dart';
import 'package:tontinefacile/domain/value_objects/regle_periodicite.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/membres/presentation/pages/fiche_membre_page.dart';
import 'package:tontinefacile/features/membres/presentation/pages/membres_page.dart';
import 'package:tontinefacile/features/tontine/application/tontine_providers.dart';

import '../../support/fakes.dart' show FakeTontineRepository;

/// Reproduit la taille d'un écran de téléphone standard (Pixel 5) : les
/// débordements de mise en page ("RenderFlex overflowed") n'apparaissent
/// souvent qu'à cette taille, pas à la taille par défaut des tests widgets
/// (800x600), beaucoup plus large.
void _tailleTelephone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Tontine _tontine() => Tontine(
      id: 't-1',
      nom: 'Cercle des amies',
      adminUid: 'admin',
      montantParNom: 25000,
      nombreDeNoms: 10,
      datePremiereEcheance: DateTime(2026, 1, 10),
      periodicite: ReglePeriodicite.tousLesNJours(7),
      reglePenalite: ReglePenalite.aucune,
      delaiGraceJours: 0,
      valeurPenalite: null,
      modeParts: ModeParts.montantFixe,
    );

void main() {
  late FakeTontineRepository tontines;

  overrides() => [
        tontineRepositoryProvider.overrideWithValue(tontines),
        currentTontineIdProvider.overrideWithValue('t-1'),
        // Ces tests exercent les actions réservées à l'administratrice
        // (attribuer des noms, modifier les coordonnées) : sans wiring
        // complet de la session/tontine courante, `isAdminProvider`
        // résoudrait à `false` par défaut et les masquerait.
        isAdminProvider.overrideWithValue(true),
      ];

  setUp(() {
    tontines = FakeTontineRepository();
    tontines.saved['t-1'] = _tontine();
  });

  testWidgets(
    'FicheMembrePage affiche un membre inscrit avec code, contact et noms '
    'sans exception ni débordement',
    (tester) async {
      _tailleTelephone(tester);
      tontines.membres['m-1'] = const Membre(
        id: 'm-1',
        nomComplet: 'Rose Domche Ateba',
        email: 'rose.domche.ateba@example.com',
        whatsapp: '+237 6 00 00 00 00',
        uid: 'uid-1',
        codeInvitation: 'ABCDEF',
      );
      tontines.noms['n-1'] = const Nom(
        id: 'n-1',
        position: 1,
        libelle: 'Nom 1',
        parts: [Part(membreId: 'm-1', fraction: 1)],
      );

      final router = GoRouter(
        initialLocation: '/membres/m-1',
        routes: [
          GoRoute(
            path: '/membres/:membreId',
            builder: (_, state) =>
                FicheMembrePage(membreId: state.pathParameters['membreId']!),
          ),
          GoRoute(path: '/membres', builder: (_, _) => const Text('MEMBRES_PAGE')),
          GoRoute(
            path: '/membres/noms/:nomId',
            builder: (_, _) => const Text('NOM_PAGE'),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Rose Domche Ateba'), findsWidgets);
      expect(find.text('ABCDEF'), findsOneWidget);
      expect(find.text('Nom 1'), findsOneWidget);

      // Ouvrir la feuille d'attribution de noms supplémentaires (la section
      // « Noms détenus » suit la carte du montant dû : on y fait défiler).
      await tester.ensureVisible(find.text('Attribuer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Attribuer'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Attribuer des noms'), findsOneWidget);

      await tester.tap(find.text('Attribuer').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Tapoter sur le nom détenu navigue vers sa page dédiée.
      await tester.ensureVisible(find.text('Nom 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nom 1'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('NOM_PAGE'), findsOneWidget);
    },
  );

  testWidgets(
    'FicheMembrePage affiche un membre en attente sans code ni contact '
    'sans exception',
    (tester) async {
      _tailleTelephone(tester);
      tontines.membres['m-2'] = const Membre(id: 'm-2', nomComplet: 'Alice Pouth');

      final router = GoRouter(
        initialLocation: '/membres/m-2',
        routes: [
          GoRoute(
            path: '/membres/:membreId',
            builder: (_, state) =>
                FicheMembrePage(membreId: state.pathParameters['membreId']!),
          ),
          GoRoute(path: '/membres', builder: (_, _) => const Text('MEMBRES_PAGE')),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Alice Pouth'), findsWidgets);
      expect(find.text("En attente d'inscription"), findsOneWidget);
      expect(find.text('Aucun nom attribué pour le moment.'), findsOneWidget);

      // Passer en mode modification puis revenir.
      await tester.tap(find.text('Modifier les coordonnées'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(TextFormField), findsWidgets);
    },
  );

  testWidgets(
    'MembresPage affiche membres et noms sans exception ni débordement',
    (tester) async {
      _tailleTelephone(tester);
      tontines.membres['m-1'] = const Membre(
        id: 'm-1',
        nomComplet: 'Rose Domche Ateba',
        whatsapp: '+237600000000',
        uid: 'uid-1',
        codeInvitation: 'ABCDEF',
      );
      tontines.membres['m-2'] = const Membre(
        id: 'm-2',
        nomComplet: 'Alice Pouth',
        actif: false,
      );
      tontines.noms['n-1'] = const Nom(
        id: 'n-1',
        position: 1,
        libelle: 'Nom 1',
        parts: [Part(membreId: 'm-1', fraction: 1)],
      );

      final router = GoRouter(
        initialLocation: '/membres',
        routes: [
          GoRoute(path: '/membres', builder: (_, _) => const MembresPage()),
          GoRoute(
            path: '/membres/ajouter',
            builder: (_, _) => const Text('AJOUTER_MEMBRE_PAGE'),
          ),
          GoRoute(
            path: '/membres/noms/nouveau',
            builder: (_, _) => const Text('ATTRIBUER_NOM_PAGE'),
          ),
          GoRoute(
            path: '/membres/noms/:nomId',
            builder: (_, _) => const Text('NOM_PAGE'),
          ),
          GoRoute(
            path: '/membres/:membreId',
            builder: (_, state) =>
                FicheMembrePage(membreId: state.pathParameters['membreId']!),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(),
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Pas encore d'échéancier : la préparation — noms, puis membres.
      expect(find.text('Nom 1'), findsOneWidget);
      expect(find.text('1'), findsWidgets);

      await tester.ensureVisible(find.text('Rose Domche Ateba'));
      await tester.pumpAndSettle();
      expect(find.text('Rose Domche Ateba'), findsOneWidget);
      expect(find.text('Alice Pouth', skipOffstage: false), findsOneWidget);
      expect(find.text('Membres désactivés (1)', skipOffstage: false), findsOneWidget);

      await tester.tap(find.text('Rose Domche Ateba'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('ABCDEF'), findsOneWidget);
    },
  );

  testWidgets('MembresPage (Android) range les membres par tour et filtre « À relancer »', (tester) async {
    _tailleGrande(tester, const Size(1080, 4000), 3);
    _troisToursParMembre(tontines);
    await _pumpMembres(tester, tontines);

    expect(tester.takeException(), isNull);
    expect(find.text('Tour en cours'), findsOneWidget);
    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('Déjà bénéficiaires'), findsOneWidget);
    expect(find.text('Tour 1 · reçu'), findsOneWidget);
    // Personne n'a payé le tour 2 : même l'ancienne bénéficiaire est à relancer.
    expect(find.text('Relancer'), findsNWidgets(3));

    // Un membre payé sort de la liste « À relancer ».
    await tester.tap(find.text('À relancer · 3'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Rose Domche Ateba'), findsOneWidget);
    expect(find.text('Tour en cours'), findsNothing);
    expect(find.text('Relancer'), findsNWidgets(3));
  });

  testWidgets(
    'MembresPage (iOS) montre les chiffres du tour et les prochains bénéficiaires',
    (tester) async {
      _tailleGrande(tester, const Size(1179, 4000), 3);
      _troisToursParMembre(tontines);
      await _pumpMembres(tester, tontines);

      expect(tester.takeException(), isNull);
      expect(find.text('ont déclaré'), findsOneWidget);
      expect(find.text('0/3'), findsOneWidget);
      expect(find.text('PROCHAINS BÉNÉFICIAIRES'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('MembresPage (bureau) affiche le tableau des cotisations du tour', (tester) async {
    _tailleGrande(tester, const Size(1440, 1400), 1);
    _troisToursParMembre(tontines);
    await _pumpMembres(tester, tontines);

    expect(tester.takeException(), isNull);
    expect(find.text('Cotisations tour 2'), findsOneWidget);
    expect(find.text('COTISATION TOUR 2'), findsOneWidget);
    expect(find.text('Non déclarée'), findsNWidgets(3));
    expect(find.text('Ajouter un membre'), findsOneWidget);

    await tester.tap(find.text('Alice Pouth'));
    await tester.pumpAndSettle();
    expect(find.text('FICHE_PAGE'), findsOneWidget);
  });
}

/// Trois membres, trois noms, trois tours : remis, en cours, à venir.
void _troisToursParMembre(FakeTontineRepository tontines) {
  const noms = ['Rose Domche Ateba', 'Alice Pouth', 'Brigitte Nkoulou'];
  const statuts = [StatutTour.remis, StatutTour.enCours, StatutTour.aVenir];
  for (var i = 0; i < 3; i++) {
    tontines.membres['m-${i + 1}'] = Membre(id: 'm-${i + 1}', nomComplet: noms[i], whatsapp: '+23760000000$i', uid: 'uid-$i');
    tontines.noms['n-${i + 1}'] = Nom(
      id: 'n-${i + 1}',
      position: i + 1,
      libelle: 'Nom ${i + 1}',
      parts: [Part(membreId: 'm-${i + 1}', fraction: 1)],
    );
    tontines.tours['tour-${i + 1}'] = Tour(
      id: 'tour-${i + 1}',
      nomId: 'n-${i + 1}',
      position: i + 1,
      datePrevue: DateTime(2026, 1, 3 + 7 * i),
      statut: statuts[i],
      montantRemis: i == 0 ? 75000 : null,
    );
  }
}

Future<void> _pumpMembres(WidgetTester tester, FakeTontineRepository tontines) async {
  final router = GoRouter(
    initialLocation: '/membres',
    routes: [
      GoRoute(path: '/membres', builder: (_, _) => const MembresPage()),
      GoRoute(path: '/membres/ajouter', builder: (_, _) => const Text('AJOUTER_MEMBRE_PAGE')),
      GoRoute(path: '/membres/:membreId', builder: (_, _) => const Text('FICHE_PAGE')),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tontineRepositoryProvider.overrideWithValue(tontines),
        currentTontineIdProvider.overrideWithValue('t-1'),
        isAdminProvider.overrideWithValue(true),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void _tailleGrande(WidgetTester tester, Size taille, double dpr) {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
