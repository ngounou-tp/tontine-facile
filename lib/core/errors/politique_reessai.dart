import 'app_exception.dart';

/// Réessai automatique des providers (Riverpod) qui échouent.
///
/// Un refus métier du serveur (lien inconnu, droits, règle non respectée)
/// ne changera pas en réessayant : l'erreur s'affiche tout de suite, avec
/// son bouton « Réessayer ». Une panne réseau ou une erreur imprévue est
/// retentée trois fois (0,4 s, 0,8 s, 1,6 s) avant d'être montrée.
Duration? politiqueReessai(int tentative, Object erreur) {
  if (erreur is Error) return null;
  if (erreur is AppException && erreur is! NetworkException) return null;
  if (tentative >= 3) return null;
  return Duration(milliseconds: 400 * (1 << tentative));
}
