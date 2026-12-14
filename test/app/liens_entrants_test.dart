import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/liens_entrants.dart';

const _site = 'https://djanguibook.vercel.app';
const _jeton = 'a1B2c3D4e5F6g7H8';

void main() {
  test('lien de paiement du site → route /p/<jeton>', () {
    expect(routeDepuisLienEntrant(Uri.parse('$_site/p/$_jeton'), webUrl: _site), '/p/$_jeton');
    expect(routeDepuisLienEntrant(Uri.parse('$_site/p/$_jeton/'), webUrl: _site), '/p/$_jeton');
  });

  test('autres liens ignorés (hôte, schéma, chemin, jeton)', () {
    for (final lien in [
      'https://ailleurs.example/p/$_jeton',
      'http://djanguibook.vercel.app/p/$_jeton',
      '$_site/connexion',
      '$_site/p/',
      '$_site/p/$_jeton/autre',
      '$_site/p/court',
      '$_site/p/jeton%20avec%20espace',
      'djanguibook://login-callback?code=x',
    ]) {
      expect(routeDepuisLienEntrant(Uri.parse(lien), webUrl: _site), isNull, reason: lien);
    }
  });

  testWidgets('un lien reçu ouvre la page de paiement', (tester) async {
    final liens = StreamController<Uri>();
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('accueil', textDirection: TextDirection.ltr)),
      GoRoute(
        path: '/p/:jeton',
        builder: (_, etat) => Text('paiement ${etat.pathParameters['jeton']}', textDirection: TextDirection.ltr),
      ),
    ]);
    await tester.pumpWidget(EcouteLiensEntrants(
      router: router,
      liens: liens.stream,
      child: WidgetsApp.router(routerConfig: router, color: const Color(0xFF000000)),
    ));
    expect(find.text('accueil'), findsOneWidget);
    liens.add(Uri.parse('https://djanguibook.vercel.app/p/$_jeton'));
    await tester.pumpAndSettle();
    expect(find.text('paiement $_jeton'), findsOneWidget);
    await liens.close();
  });
}
