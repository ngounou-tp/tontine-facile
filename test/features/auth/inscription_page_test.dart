import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/data/services/inscription_service.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/auth/presentation/pages/connexion_page.dart';
import 'package:tontinefacile/features/auth/presentation/pages/inscription_page.dart';

import '../../support/fakes.dart';

/// Sans confirmation d'e-mail (projet de développement), l'inscription
/// ramène à l'écran de connexion, e-mail déjà rempli, sans laisser de
/// session ouverte.
void main() {
  testWidgets("compte créé sans confirmation : retour à la connexion, e-mail rempli", (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = FakeAuthService();
    final container = ProviderContainer(
      overrides: [
        inscriptionServiceProvider.overrideWithValue(
          InscriptionService(authService: auth, groupes: FakeGroupesRepository(auth: auth), preferences: FakePreferencesSession()),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      initialLocation: '/inscription',
      routes: [
        GoRoute(path: '/inscription', builder: (_, _) => const InscriptionPage()),
        GoRoute(path: '/connexion', builder: (_, state) => ConnexionPage(email: state.extra as String?)),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'aicha@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(find.text('Bon retour parmi nous'), findsOneWidget);
    expect(find.text('Compte créé. Connectez-vous avec votre e-mail et votre mot de passe.'), findsOneWidget);
    final email = tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    expect(email.controller!.text, 'aicha@example.com');
    expect(auth.currentUser, isNull);
  });
}
