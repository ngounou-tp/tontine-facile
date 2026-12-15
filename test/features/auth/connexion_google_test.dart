import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/auth/presentation/pages/connexion_page.dart';
import 'package:tontinefacile/features/demo/demo.dart';

import '../../support/fakes.dart';

class _DemoGoogle implements DemoService {
  final connexions = <String>[];

  @override
  Future<EtatDemo?> etat() async => const EtatDemo(
        comptes: [],
        motDePasse: 'x',
        codeInvitation: 'DEMO24',
        google: [
          CompteGoogleDemo(cle: 'kevin', email: 'google.kevin@demo.djanguibook.test', nom: 'Kevin Tchoupo', neuf: true),
          CompteGoogleDemo(cle: 'aicha', email: 'presidente@demo.djanguibook.test', nom: 'Aïcha Ndiaye', neuf: false),
        ],
      );

  @override
  Future<void> reinitialiser() async {}

  @override
  Future<void> connecterGoogle(String cle) async => connexions.add(cle);
}

/// « Continuer avec Google » : affiché seulement si la vraie connexion est
/// configurée ou si la démo de dev la simule ; la simulation ouvre un
/// sélecteur de comptes fictifs.
void main() {
  Future<void> ouvrir(WidgetTester tester, {required bool google, DemoService? demo}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        authServiceProvider.overrideWithValue(FakeAuthService()),
        googleDisponibleProvider.overrideWithValue(AsyncData(google)),
        demoServiceProvider.overrideWithValue(demo),
      ],
      child: const MaterialApp(home: ConnexionPage()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('Google non configuré, pas de démo : pas de bouton', (tester) async {
    await ouvrir(tester, google: false);
    expect(find.text('Continuer avec Google'), findsNothing);
  });

  testWidgets('Google configuré : bouton affiché', (tester) async {
    await ouvrir(tester, google: true);
    expect(find.text('Continuer avec Google'), findsOneWidget);
  });

  testWidgets('démo de dev : sélecteur de comptes Google simulés', (tester) async {
    final demo = _DemoGoogle();
    await ouvrir(tester, google: false, demo: demo);
    await tester.ensureVisible(find.text('Continuer avec Google'));
    await tester.tap(find.text('Continuer avec Google'));
    await tester.pumpAndSettle();

    expect(find.text('Choisir un compte'), findsOneWidget);
    expect(find.text('Aïcha Ndiaye'), findsOneWidget);
    // Vraie connexion non configurée : pas de « vrai compte ».
    expect(find.text('Utiliser un vrai compte Google'), findsNothing);

    await tester.tap(find.text('Kevin Tchoupo'));
    await tester.pumpAndSettle();
    expect(demo.connexions, ['kevin']);
    expect(find.text('Choisir un compte'), findsNothing);
  });

  testWidgets('démo de dev et Google configuré : le vrai compte reste proposé', (tester) async {
    await ouvrir(tester, google: true, demo: _DemoGoogle());
    await tester.ensureVisible(find.text('Continuer avec Google'));
    await tester.tap(find.text('Continuer avec Google'));
    await tester.pumpAndSettle();
    expect(find.text('Utiliser un vrai compte Google'), findsOneWidget);
  });
}
