/// Nature d'un groupe : tontine rotative, caisse d'épargne et de crédit, ou
/// boutique qui vend par cotisations échelonnées.
enum TypeGroupe {
  tontine('tontine'),
  caisse('caisse'),
  commerce('commerce');

  const TypeGroupe(this.id);

  final String id;

  static TypeGroupe fromId(String id) => values.firstWhere(
        (type) => type.id == id,
        orElse: () => throw FormatException('Type de groupe inconnu : $id'),
      );
}
