/// Opérateur Mobile Money qui reçoit les versements d'une boutique.
///
/// [id] est la valeur stockée côté serveur (`shop_payout_accounts.operator`).
enum OperateurMobileMoney {
  mtn('mtn'),
  orange('orange');

  const OperateurMobileMoney(this.id);

  final String id;

  static OperateurMobileMoney fromId(String id) => values.firstWhere(
        (operateur) => operateur.id == id,
        orElse: () => throw FormatException('Opérateur inconnu : $id'),
      );
}
