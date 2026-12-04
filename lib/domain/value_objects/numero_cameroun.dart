import '../enums/operateur_mobile_money.dart';

/// Numéro de mobile camerounais au format national : 9 chiffres commençant
/// par 6 (`677123456`). C'est le format attendu par le serveur et par les
/// opérateurs Mobile Money.
extension type const NumeroCameroun._(String chiffres) {
  /// Lit une saisie libre (`+237 677 12 34 56`, `00237677123456`,
  /// `677-12-34-56`...) ; `null` si elle ne donne pas un numéro mobile
  /// camerounais valide.
  static NumeroCameroun? lire(String saisie) {
    var chiffres = saisie.replaceAll(RegExp(r'\D'), '');
    if (chiffres.startsWith('00237')) {
      chiffres = chiffres.substring(5);
    } else if (chiffres.startsWith('237') && chiffres.length == 12) {
      chiffres = chiffres.substring(3);
    }
    return _format.hasMatch(chiffres) ? NumeroCameroun._(chiffres) : null;
  }

  static final _format = RegExp(r'^6\d{8}$');

  /// Opérateur le plus probable d'après le préfixe, pour pré-remplir un
  /// choix — jamais pour l'imposer : la portabilité des numéros existe.
  /// `null` quand le préfixe ne permet pas de trancher.
  OperateurMobileMoney? get operateurProbable {
    final deux = chiffres.substring(0, 2);
    if (deux == '67') return OperateurMobileMoney.mtn;
    if (deux == '69') return OperateurMobileMoney.orange;
    if (deux == '65') {
      final troisieme = int.parse(chiffres[2]);
      return troisieme <= 4 ? OperateurMobileMoney.mtn : OperateurMobileMoney.orange;
    }
    return null;
  }

  /// `6 77 12 34 56` : groupé comme on le dicte au téléphone.
  String get affiche =>
      '${chiffres[0]} ${chiffres.substring(1, 3)} ${chiffres.substring(3, 5)} '
      '${chiffres.substring(5, 7)} ${chiffres.substring(7)}';

  /// `6 •• •• 34 56` : assez pour reconnaître son numéro, pas assez pour le
  /// recopier par-dessus l'épaule.
  String get masque => '${chiffres[0]} •• •• ${chiffres.substring(5, 7)} ${chiffres.substring(7)}';
}
