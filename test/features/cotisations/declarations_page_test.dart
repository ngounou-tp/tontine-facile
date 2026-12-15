import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/declaration.dart';
import 'package:tontinefacile/domain/entities/membre.dart';
import 'package:tontinefacile/domain/entities/nom.dart';
import 'package:tontinefacile/domain/entities/part.dart';
import 'package:tontinefacile/domain/entities/session.dart';
import 'package:tontinefacile/domain/entities/tontine.dart';
import 'package:tontinefacile/domain/entities/tour.dart';
import 'package:tontinefacile/domain/enums/mode_parts.dart';
import 'package:tontinefacile/domain/enums/regle_penalite.dart';
import 'package:tontinefacile/domain/enums/statut_declaration.dart';
import 'package:tontinefacile/domain/enums/statut_tour.dart';
import 'package:tontinefacile/domain/value_objects/regle_periodicite.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/cotisations/presentation/pages/declarations_en_attente_page.dart';
import 'package:tontinefacile/features/tontine/application/tontine_providers.dart';

import '../../support/fakes.dart' show FakeTontineRepository;

void _taille(WidgetTester tester, Size taille, double dpr) {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Tontine _tontine() => Tontine(
      id: 't-1',
      nom: 'Tontine des amies',
      adminUid: 'admin-uid',
      montantParNom: 25000,
      nombreDeNoms: 3,
      datePremiereEcheance: DateTime(2026, 11, 5),
      periodicite: ReglePeriodicite.tousLesNJours(30),
      reglePenalite: ReglePenalite.aucune,
      delaiGraceJours: 0,
      valeurPenalite: null,
      modeParts: ModeParts.montantFixe,
    );

/// Trois membres, le tour 2 en cours (bénéficiaire Alice Pouth) ; Alice a
/// déclaré, Rose a été refusée au tour 1.
void _groupe(FakeTontineRepository tontines) {
  tontines.saved['t-1'] = _tontine();
  const noms = ['Rose Domche Ateba', 'Alice Pouth', 'Brigitte Nkoulou'];
  const statuts = [StatutTour.remis, StatutTour.enCours, StatutTour.aVenir];
  for (var i = 0; i < 3; i++) {
    tontines.membres['m-${i + 1}'] = Membre(id: 'm-${i + 1}', nomComplet: noms[i], uid: 'uid-$i');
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
      datePrevue: DateTime(2026, 11 + i, 5),
      statut: statuts[i],
    );
  }
  tontines.declarations['d-1'] = Declaration(
    id: 'd-1',
    tourId: 'tour-2',
    nomId: 'n-2',
    membreId: 'm-2',
    montantDeclare: 25000,
    datePaiement: DateTime(2026, 12, 3),
    preuveId: 'p-1',
    statut: StatutDeclaration.enAttente,
    createdAt: DateTime(2026, 12, 3),
  );
  tontines.declarations['d-2'] = Declaration(
    id: 'd-2',
    tourId: 'tour-1',
    nomId: 'n-1',
    membreId: 'm-1',
    montantDeclare: 10000,
    datePaiement: DateTime(2026, 11, 2),
    preuveId: 'p-2',
    statut: StatutDeclaration.contestee,
    motifContestation: 'Montant illisible',
    createdAt: DateTime(2026, 11, 2),
  );
}

void main() {
  late FakeTontineRepository tontines;

  setUp(() {
    tontines = FakeTontineRepository();
    _groupe(tontines);
  });

  Future<void> pumpPage(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/declarations',
      routes: [
        GoRoute(path: '/declarations', builder: (_, _) => const DeclarationsEnAttentePage()),
        GoRoute(path: '/declarations/:id', builder: (_, _) => const Text('DETAIL_PAGE')),
        GoRoute(path: '/membres', builder: (_, _) => const Text('MEMBRES_PAGE')),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tontineRepositoryProvider.overrideWithValue(tontines),
          currentTontineIdProvider.overrideWithValue('t-1'),
          isAdminProvider.overrideWithValue(true),
          sessionProvider.overrideWith(
            (ref) => Stream.value(const Session(utilisateur: AppUser(uid: 'admin-uid'))),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Android : déclaration en attente validable sur la carte, membres à relancer', (tester) async {
    _taille(tester, const Size(1080, 4000), 3);
    await pumpPage(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('En attente · 1'), findsOneWidget);
    expect(find.text('Tour 2 — Alice Pouth'), findsOneWidget);
    expect(find.text('1 en attente sur 1'), findsOneWidget);
    expect(find.text('Alice Pouth'), findsOneWidget);
    expect(find.text('Rose Domche Ateba'), findsNothing);
    expect(find.text("2 membres n'ont pas encore déclaré pour le tour 2."), findsOneWidget);

    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tontines.declarations['d-1']!.statut, StatutDeclaration.validee);

    await tester.tap(find.text('Relancer les membres'));
    await tester.pumpAndSettle();
    expect(find.text('MEMBRES_PAGE'), findsOneWidget);
  });

  testWidgets('Android : l’onglet Refusées montre le motif', (tester) async {
    _taille(tester, const Size(1080, 4000), 3);
    await pumpPage(tester);

    await tester.tap(find.text('Refusées'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Rose Domche Ateba'), findsOneWidget);
    expect(find.textContaining('Montant illisible'), findsOneWidget);

    await tester.tap(find.text('Rose Domche Ateba'));
    await tester.pumpAndSettle();
    expect(find.text('DETAIL_PAGE'), findsOneWidget);
  });

  testWidgets(
    'iOS : étapes Déclarée → Validation → Cagnotte',
    (tester) async {
      _taille(tester, const Size(1179, 4000), 3);
      await pumpPage(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Déclarée'), findsOneWidget);
      expect(find.text('Validation'), findsOneWidget);
      expect(find.text('Cagnotte'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('bureau : tableau pleine largeur, le détail glisse depuis la droite', (tester) async {
    _taille(tester, const Size(1440, 1400), 1);
    await pumpPage(tester);

    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Les versements que les membres déclarent avoir faits'), findsOneWidget);
    // Tableau : membre, tour et bénéficiaire, montant, date, statut.
    expect(find.text('Alice Pouth'), findsWidgets);
    expect(find.text('Déclaration · Tour 2'), findsNothing);

    // Une ligne ouverte : le panneau de détail.
    await tester.tap(find.text('Alice Pouth').first);
    await tester.pumpAndSettle();
    expect(find.text('Déclaration · Tour 2'), findsOneWidget);
    expect(find.text('En attente de validation'), findsOneWidget);
    expect(find.text('Ajoutée à la cagnotte du tour 2'), findsOneWidget);
    expect(find.text('Valider le versement'), findsOneWidget);

    // Refus avec le motif saisi dans le panneau : pas de boîte de dialogue.
    await tester.enterText(find.byType(TextField), 'Capture floue');
    await tester.tap(find.text('Refuser…'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tontines.declarations['d-1']!.statut, StatutDeclaration.contestee);
    expect(tontines.declarations['d-1']!.motifContestation, 'Capture floue');
  });
}
