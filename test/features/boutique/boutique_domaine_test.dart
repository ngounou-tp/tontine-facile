import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import 'package:tontinefacile/core/errors/app_exception.dart';
import 'package:tontinefacile/data/services/inscription_service.dart';
import 'package:tontinefacile/data/supabase/supabase_codecs.dart';
import 'package:tontinefacile/data/supabase/supabase_errors.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/boutique.dart';
import 'package:tontinefacile/domain/enums/categorie_boutique.dart';
import 'package:tontinefacile/domain/enums/operateur_mobile_money.dart';
import 'package:tontinefacile/domain/enums/type_groupe.dart';
import 'package:tontinefacile/domain/rules/validation_boutique.dart';
import 'package:tontinefacile/domain/value_objects/numero_cameroun.dart';
import 'package:tontinefacile/features/boutique/presentation/widgets/numero_field.dart';
import 'package:tontinefacile/shared/widgets/monogram.dart';

import '../../support/fakes.dart';

NumeroCameroun _numero(String saisie) => NumeroCameroun.lire(saisie)!;

Boutique _boutique({
  String nom = 'Électro Akwa',
  String ville = 'Douala',
  String? description,
  CompteVersement? versement,
}) =>
    Boutique(
      id: '',
      nom: nom,
      categorie: CategorieBoutique.electromenager,
      ville: ville,
      telephoneContact: _numero('677123456'),
      description: description,
      versement: versement,
    );

void main() {
  group('NumeroCameroun', () {
    test('lit les saisies courantes', () {
      for (final saisie in ['677123456', '+237 677 12 34 56', '00237677123456', '237677123456', '677-12-34-56']) {
        expect(NumeroCameroun.lire(saisie)?.chiffres, '677123456', reason: saisie);
      }
    });

    test('refuse ce qui n’est pas un mobile camerounais', () {
      for (final saisie in ['', '77123456', '6771234567', '277123456', 'abc', '2376771234']) {
        expect(NumeroCameroun.lire(saisie), isNull, reason: saisie);
      }
    });

    test("devine l'opérateur d'après le préfixe, sans trancher quand c'est impossible", () {
      expect(_numero('677123456').operateurProbable, OperateurMobileMoney.mtn);
      expect(_numero('651123456').operateurProbable, OperateurMobileMoney.mtn);
      expect(_numero('656123456').operateurProbable, OperateurMobileMoney.orange);
      expect(_numero('699123456').operateurProbable, OperateurMobileMoney.orange);
      expect(_numero('620123456').operateurProbable, isNull);
    });

    test('affiche groupé, et masque assez pour ne pas être recopié', () {
      final numero = _numero('677123456');
      expect(numero.affiche, '6 77 12 34 56');
      expect(numero.masque, '6 •• •• 34 56');
    });
  });

  group('saisie du numéro', () {
    final formateur = NumeroCamerounFormatter();
    String saisir(String texte) =>
        formateur.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: texte)).text;

    test('groupe au fil de la frappe et s’arrête à 9 chiffres', () {
      expect(saisir('6'), '6');
      expect(saisir('677'), '6 77');
      expect(saisir('67712'), '6 77 12');
      expect(saisir('677123456'), '6 77 12 34 56');
      expect(saisir('6771234567'), '6 77 12 34 56');
    });

    test("retire l'indicatif collé depuis un contact", () {
      expect(saisir('+237 677 12 34 56'), '6 77 12 34 56');
      expect(saisir('00237677123456'), '6 77 12 34 56');
    });
  });

  group('ValidationBoutique', () {
    const validation = ValidationBoutique();

    test('une boutique complète est valide, avec ou sans versement', () {
      expect(validation.erreurs(_boutique()), isEmpty);
      expect(
        validation.erreurs(_boutique(
          versement: CompteVersement(
            operateur: OperateurMobileMoney.mtn,
            numero: _numero('677123456'),
            titulaire: 'Mireille Ngo',
          ),
        )),
        isEmpty,
      );
    });

    test('signale chaque règle non respectée', () {
      expect(
        validation.erreurs(_boutique(
          nom: ' A ',
          ville: '',
          description: 'x' * 281,
          versement: CompteVersement(
            operateur: OperateurMobileMoney.orange,
            numero: _numero('699123456'),
            titulaire: ' ',
          ),
        )),
        [
          ErreurBoutique.nomTropCourt,
          ErreurBoutique.villeManquante,
          ErreurBoutique.descriptionTropLongue,
          ErreurBoutique.titulaireManquant,
        ],
      );
      expect(() => validation.valider(_boutique(nom: '')), throwsArgumentError);
    });
  });

  test('monogramme : deux initiales, accents et casse respectés', () {
    expect(Monogram.initiales('électro akwa store'), 'ÉA');
    expect(Monogram.initiales('  Mireille  '), 'M');
    expect(Monogram.initiales(''), '');
  });

  group('codecs boutique', () {
    test('lignes serveur → Boutique, versement absent pour un client', () {
      final boutique = boutiqueFromRows(
        {'id': 'g1', 'name': 'Électro Akwa'},
        {'category': 'mode_beaute', 'town': 'Douala', 'contact_phone': '677123456', 'description': null},
        null,
      );
      expect(boutique.id, 'g1');
      expect(boutique.categorie, CategorieBoutique.modeBeaute);
      expect(boutique.telephoneContact.chiffres, '677123456');
      expect(boutique.versement, isNull);

      final avecVersement = boutiqueFromRows(
        {'id': 'g1', 'name': 'Électro Akwa'},
        {'category': 'inconnue', 'town': 'Douala', 'contact_phone': '677123456'},
        {'operator': 'orange', 'phone': '699123456', 'holder_name': 'Mireille Ngo'},
      );
      expect(avecVersement.categorie, CategorieBoutique.autre, reason: 'catégorie future : repli sur « autre »');
      expect(avecVersement.versement?.operateur, OperateurMobileMoney.orange);
    });

    test('Boutique → paramètres de create_shop, sans description vide', () {
      expect(profilBoutiqueToRow(_boutique(ville: ' Douala ', description: '  ')), {
        'category': 'electromenager',
        'categories': ['electromenager'],
        'town': 'Douala',
        'contact_phone': '677123456',
      });
      expect(
        compteVersementToRow(CompteVersement(
          operateur: OperateurMobileMoney.mtn,
          numero: _numero('+237 677 12 34 56'),
          titulaire: ' Mireille Ngo ',
        )),
        {'operator': 'mtn', 'phone': '677123456', 'holder_name': 'Mireille Ngo'},
      );
    });

    test('les refus du serveur deviennent des messages', () {
      for (final code in ['invalid_phone', 'not_a_shop']) {
        final erreur = mapSupabaseError(sb.PostgrestException(message: code, code: '22023'));
        expect(erreur, isA<DonneesInvalidesException>().having((e) => e.details, 'details', code));
        expect((erreur as AppException).message, isNot(contains('Une erreur')), reason: code);
      }
    });
  });

  group('ouverture de boutique', () {
    const mireille = AppUser(uid: 'uid-mireille', email: 'mireille@example.com', emailVerified: true);
    late FakeAuthService auth;
    late FakeBoutiqueRepository boutiques;
    late FakeGroupesRepository groupes;
    late FakePreferencesSession preferences;
    late InscriptionService service;

    setUp(() {
      auth = FakeAuthService(utilisateur: mireille);
      boutiques = FakeBoutiqueRepository(auth: auth);
      groupes = FakeGroupesRepository(auth: auth, boutiques: boutiques);
      preferences = FakePreferencesSession();
      service = InscriptionService(authService: auth, groupes: groupes, preferences: preferences);
    });

    test('la propriétaire voit sa boutique affichée, en tant que boutique', () async {
      final groupeId = await service.creerBoutique(nomCompletProprietaire: ' Mireille Ngo ', boutiqueSansId: _boutique());

      final session = await service.session
          .firstWhere((session) => session?.profil?.groupeId == groupeId)
          .timeout(const Duration(seconds: 2));
      final profil = session!.profil!;
      expect(profil.type, TypeGroupe.commerce);
      expect(profil.estBoutique, isTrue);
      expect(profil.estProprietaire, isTrue);
      expect(profil.estGestionnaire, isTrue);
      expect(boutiques.boutiques[groupeId]?.nom, 'Électro Akwa');
    });

    test('une boutique invalide est refusée avant tout appel au serveur', () async {
      await expectLater(
        service.creerBoutique(nomCompletProprietaire: 'Mireille', boutiqueSansId: _boutique(nom: 'A')),
        throwsArgumentError,
      );
      expect(boutiques.boutiques, isEmpty);
    });

    test('sans session, rien ne se crée', () async {
      await auth.signOut();
      await expectLater(
        service.creerBoutique(nomCompletProprietaire: 'Mireille', boutiqueSansId: _boutique()),
        throwsA(isA<SignInRequiredException>()),
      );
    });
  });
}
