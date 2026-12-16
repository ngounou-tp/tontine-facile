import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/profil.dart';
import 'package:tontinefacile/domain/entities/session.dart';
import 'package:tontinefacile/domain/enums/role_membre.dart';
import 'package:tontinefacile/domain/enums/type_groupe.dart';
import 'package:tontinefacile/shared/layout/sections.dart';

/// Au téléphone, chaque écran que le bureau montre doit se retrouver dans un
/// onglet ou sous « Plus », pour chaque type de compte : rien ne dépend d'un
/// lien caché dans une page.
void main() {
  const utilisateur = AppUser(uid: 'u1', email: 'awa@example.com', emailVerified: true);
  Session session(TypeGroupe type, Set<RoleMembre> roles) => Session(
        utilisateur: utilisateur,
        profil: Profil(uid: 'u1', tontineId: 'g1', membreId: 'm1', roles: roles, type: type),
      );

  final comptes = <String, Session?>{
    'client sans groupe': const Session(utilisateur: utilisateur),
    'boutique : propriétaire': session(TypeGroupe.commerce, {RoleMembre.proprietaire}),
    'boutique : vendeur': session(TypeGroupe.commerce, {RoleMembre.membre}),
    'tontine : bureau': session(TypeGroupe.tontine, {RoleMembre.tresorier}),
    'tontine : membre': session(TypeGroupe.tontine, {RoleMembre.membre}),
    'caisse : bureau': session(TypeGroupe.caisse, {RoleMembre.president}),
    'caisse : membre': session(TypeGroupe.caisse, {RoleMembre.membre}),
  };

  for (final MapEntry(key: nom, value: s) in comptes.entries) {
    group(nom, () {
      final navigation = NavigationEspace.pour(s);
      final telephone = {for (final x in [...navigation.mobiles, ...navigation.horsOnglets]) x.chemin};

      test('chaque écran du bureau est dans un onglet ou sous « Plus »', () {
        final manquants = [for (final x in navigation.toutes) if (!telephone.contains(x.chemin)) x.chemin];
        expect(manquants, isEmpty);
      });

      test('cinq onglets au plus, « Plus » compris', () {
        final onglets = navigation.mobiles.length + (navigation.horsOnglets.isEmpty ? 0 : 1);
        expect(onglets, lessThanOrEqualTo(5));
      });

      test('chaque destination garde la barre d’onglets et allume le bon onglet', () {
        for (final x in [...navigation.mobiles, ...navigation.horsOnglets]) {
          expect(navigation.afficheBarreMobile(x.chemin), isTrue, reason: x.chemin);
          final dansPlus = navigation.horsOnglets.contains(x);
          expect(navigation.dansPlus(x.chemin), dansPlus, reason: x.chemin);
        }
      });

      test('notifications, réglages et groupes toujours joignables', () {
        expect(telephone, containsAll([AppRouter.notificationsPath, AppRouter.reglagesPath, AppRouter.groupesPath]));
      });
    });
  }
}
