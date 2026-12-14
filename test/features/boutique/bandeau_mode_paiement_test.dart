import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/domain/entities/marche.dart';
import 'package:tontinefacile/features/boutique/presentation/widgets/bandeau_mode_paiement.dart';
import 'package:tontinefacile/features/marche/application/marche_providers.dart';
import 'package:tontinefacile/l10n/gen/app_localizations.dart';

/// Hors production, le testeur voit avant de payer si l'argent est simulé
/// ou réel.
void main() {
  Future<void> pump(WidgetTester tester, EtatPaiements? etat) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [etatPaiementsProvider.overrideWith((ref) async => etat)],
      child: const MaterialApp(
        locale: Locale('fr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: Scaffold(body: SizedBox(width: 320, child: BandeauModePaiement())),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('paiements simulés : numéros de test rappelés', (tester) async {
    await pump(tester, const EtatPaiements(fournisseur: FournisseurPaiements.simule));
    expect(find.text('Paiements simulés'), findsOneWidget);
    expect(find.textContaining('0000'), findsOneWidget);
  });

  testWidgets('MeSomb en production : argent réel annoncé', (tester) async {
    await pump(tester, const EtatPaiements(fournisseur: FournisseurPaiements.mesomb, enDirect: true));
    expect(find.text('Mobile Money réel'), findsOneWidget);
  });

  testWidgets('clés MeSomb refusées', (tester) async {
    await pump(
      tester,
      const EtatPaiements(fournisseur: FournisseurPaiements.mesomb, joignable: false, code: 'provider_misconfigured'),
    );
    expect(find.text('Clés MeSomb refusées'), findsOneWidget);
  });

  testWidgets('aucun fournisseur', (tester) async {
    await pump(tester, const EtatPaiements(fournisseur: FournisseurPaiements.indisponible, joignable: false));
    expect(find.text('Aucun fournisseur de paiement'), findsOneWidget);
  });

  testWidgets('production (null) : rien affiché', (tester) async {
    await pump(tester, null);
    expect(find.byType(Text), findsNothing);
  });

  test('lecture de la réponse du serveur', () {
    final etat = EtatPaiements.depuisJson({'mode': 'mesomb', 'joignable': true, 'enDirect': false});
    expect(etat.fournisseur, FournisseurPaiements.mesomb);
    expect(etat.joignable, isTrue);
    expect(etat.enDirect, isFalse);
    expect(EtatPaiements.depuisJson(null).fournisseur, FournisseurPaiements.indisponible);
  });
}
