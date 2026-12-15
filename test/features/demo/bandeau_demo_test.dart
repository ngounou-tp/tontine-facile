import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/auth/presentation/pages/connexion_page.dart';
import 'package:tontinefacile/features/demo/demo.dart';

import '../../support/fakes.dart';

class _Demo implements DemoService {
  @override
  Future<EtatDemo?> etat() async => const EtatDemo(
        comptes: [CompteDemo(parcours: 'client', email: 'client@demo.djanguibook.test', nom: 'Jean Fouda')],
        motDePasse: 'x',
        codeInvitation: 'DEMO24',
      );
  @override
  Future<void> reinitialiser() async {}
  @override
  Future<void> connecterGoogle(String cle) async {}
}

/// Démo active (projet de dev) : le bandeau « Mode démo » est en tête de la
/// connexion, visible sans défiler même sur un portable bas ; sans démo, rien.
void main() {
  Future<void> pump(WidgetTester tester, {DemoService? demo}) async {
    tester.view.physicalSize = const Size(1366, 657);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authServiceProvider.overrideWithValue(FakeAuthService()),
        googleDisponibleProvider.overrideWithValue(const AsyncData(true)),
        demoServiceProvider.overrideWithValue(demo),
      ],
      child: const MaterialApp(home: ConnexionPage()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('démo active : bandeau visible d’emblée, il ouvre les comptes', (tester) async {
    await pump(tester, demo: _Demo());
    final bandeau = find.text('Mode démo');
    expect(bandeau, findsOneWidget);
    expect(tester.getRect(bandeau).bottom, lessThan(657 / 2), reason: 'en haut de l’écran, sans défiler');

    await tester.tap(bandeau);
    await tester.pumpAndSettle();
    expect(find.text('Comptes de démonstration'), findsOneWidget);
    expect(find.textContaining('Jean Fouda'), findsOneWidget);
  });

  testWidgets('sans démo (production) : pas de bandeau', (tester) async {
    await pump(tester);
    expect(find.text('Mode démo'), findsNothing);
  });
}
