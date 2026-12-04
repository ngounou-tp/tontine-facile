import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/data/services/inscription_service.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/auth/presentation/pages/choix_parcours_page.dart';
import 'package:tontinefacile/features/auth/presentation/pages/connexion_page.dart';
import 'package:tontinefacile/features/auth/presentation/pages/inscription_page.dart';
import 'package:tontinefacile/features/auth/presentation/pages/nouveau_mot_de_passe_page.dart';
import 'package:tontinefacile/features/auth/presentation/pages/rejoindre_tontine_page.dart';
import 'package:tontinefacile/features/auth/presentation/pages/verify_email_page.dart';
import 'package:tontinefacile/features/auth/presentation/widgets/auth_scaffold.dart';

import '../../support/fakes.dart';

/// Les écrans d'authentification tiennent dans l'écran, sans défiler, sur
/// un petit Android (360 × 640) comme sur un iPhone courant (390 × 844),
/// clavier fermé. Le vrai Plus Jakarta Sans est chargé : les largeurs de
/// texte sont celles de l'appareil, pas celles de la police de test.
void main() {
  setUpAll(() async {
    final police = FontLoader(AppTypography.famille);
    for (final graisse in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final octets = File('assets/fonts/PlusJakartaSans-$graisse.ttf').readAsBytesSync();
      police.addFont(Future.value(ByteData.sublistView(octets)));
    }
    await police.load();
  });

  const tailles = {'petit Android': Size(360, 640), 'iPhone': Size(390, 844)};

  final ecrans = <String, Widget Function()>{
    'connexion': () => const ConnexionPage(),
    'connexion après inscription': () => const ConnexionPage(email: 'aicha@example.com'),
    'inscription': () => const InscriptionPage(),
    'inscription avec code': () => const InscriptionPage(codeInvitation: 'ABC123'),
    'e-mail à confirmer': () => const VerifyEmailPage(email: 'aicha.ndiaye@example.com'),
    'nouveau mot de passe': () => const NouveauMotDePassePage(),
    'rejoindre avec un code': () => const RejoindreTontinePage(),
    'bienvenue': () => const ChoixParcoursPage(),
  };

  Future<void> afficher(WidgetTester tester, Widget page, Size taille) async {
    tester.view.physicalSize = taille * 3;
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
    final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => page)]);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  double debordement(WidgetTester tester) {
    final feuille = find.descendant(of: find.byKey(AuthScaffold.cleContenu), matching: find.byType(Scrollable)).first;
    return tester.state<ScrollableState>(feuille).position.maxScrollExtent;
  }

  for (final MapEntry(key: taille, value: dimensions) in tailles.entries) {
    for (final MapEntry(key: nom, value: page) in ecrans.entries) {
      testWidgets('$nom tient sans défiler ($taille)', (tester) async {
        await afficher(tester, page(), dimensions);
        expect(tester.takeException(), isNull);
        expect(debordement(tester), 0, reason: '$nom déborde de ${debordement(tester)} px');
      });
    }

    // Sur iOS, « Continuer avec Apple » s'ajoute : le pire cas.
    testWidgets('connexion avec Apple tient sans défiler ($taille)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await afficher(tester, const ConnexionPage(), dimensions);
        expect(tester.takeException(), isNull);
        expect(debordement(tester), 0, reason: 'déborde de ${debordement(tester)} px');
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }
}
