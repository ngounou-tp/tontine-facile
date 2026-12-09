import 'dart:io';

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
import 'package:tontinefacile/shared/widgets/brand_backdrop.dart';

import '../../support/fakes.dart';

/// Ordinateur et web : chaque écran d'authentification passe en écran
/// partagé (récit de la marque à gauche, formulaire à droite) sans
/// débordement, du portable 1024 × 768 au grand écran 1920 × 1080.
void main() {
  setUpAll(() async {
    final police = FontLoader(AppTypography.famille);
    for (final graisse in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final octets = File('assets/fonts/PlusJakartaSans-$graisse.ttf').readAsBytesSync();
      police.addFont(Future.value(ByteData.sublistView(octets)));
    }
    await police.load();
  });

  const tailles = {'portable': Size(1024, 768), 'grand écran': Size(1920, 1080)};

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
    tester.view.physicalSize = taille;
    tester.view.devicePixelRatio = 1;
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

  for (final MapEntry(key: taille, value: dimensions) in tailles.entries) {
    for (final MapEntry(key: nom, value: page) in ecrans.entries) {
      testWidgets('$nom : écran partagé sans débordement ($taille)', (tester) async {
        await afficher(tester, page(), dimensions);
        expect(tester.takeException(), isNull);
        // Le formulaire est à droite, le récit de la marque à gauche.
        final formulaire = tester.getTopLeft(find.byKey(AuthScaffold.cleContenu));
        expect(formulaire.dx, greaterThan(dimensions.width / 3));
        expect(find.byType(BrandBackdrop), findsWidgets);
      });
    }
  }
}
