import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/l10n/gen/app_localizations.dart';
import 'package:tontinefacile/shared/widgets/tableau.dart';

/// Tableau de bureau : pagination « 1–10 sur 25 », tri par colonne, clic.
void main() {
  Future<List<int>> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ouvertes = <int>[];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TableauDonnees<int>(
            lignes: [for (var i = 1; i <= 25; i++) i],
            onTap: ouvertes.add,
            colonnes: [
              ColonneTableau(libelle: 'Numéro', tri: (a, b) => a.compareTo(b), cellule: (i) => Text('Ligne $i')),
            ],
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    return ouvertes;
  }

  testWidgets('dix lignes par page, puis la suivante', (tester) async {
    await pump(tester);
    expect(find.text('1–10 sur 25'), findsOneWidget);
    expect(find.text('Ligne 10'), findsOneWidget);
    expect(find.text('Ligne 11'), findsNothing);

    await tester.tap(find.byTooltip('Page suivante'));
    await tester.pumpAndSettle();
    expect(find.text('11–20 sur 25'), findsOneWidget);
    expect(find.text('Ligne 11'), findsOneWidget);

    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(find.text('21–25 sur 25'), findsOneWidget);
    expect(find.text('Ligne 25'), findsOneWidget);
  });

  testWidgets('trier par la colonne inverse l’ordre au second clic', (tester) async {
    await pump(tester);
    await tester.tap(find.text('NUMÉRO'));
    await tester.pumpAndSettle();
    expect(find.text('Ligne 1'), findsOneWidget);
    await tester.tap(find.text('NUMÉRO'));
    await tester.pumpAndSettle();
    expect(find.text('Ligne 25'), findsOneWidget);
    expect(find.text('Ligne 1'), findsNothing);
  });

  testWidgets('une ligne se touche', (tester) async {
    final ouvertes = await pump(tester);
    await tester.tap(find.text('Ligne 4'));
    expect(ouvertes, [4]);
  });
}
