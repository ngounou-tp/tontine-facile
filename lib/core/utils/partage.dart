import 'package:url_launcher/url_launcher.dart';

import '../../data/supabase/supabase_config.dart';
import '../../domain/value_objects/numero_cameroun.dart';

/// Ouvre WhatsApp (application ou site) sur une conversation avec
/// [telephone] (numéro camerounais), le [message] déjà écrit. Sans numéro,
/// WhatsApp laisse choisir le destinataire. `false` si rien n'a pu s'ouvrir.
Future<bool> ouvrirWhatsApp({required String message, String? telephone}) {
  final numero = telephone == null ? null : NumeroCameroun.lire(telephone);
  final uri = Uri.https('wa.me', numero == null ? '/' : '/237${numero.chiffres}', {'text': message});
  return _ouvrir(uri);
}

/// Compose le numéro (mobile) ; sur ordinateur, l'application d'appel du
/// système s'il y en a une.
Future<bool> appeler(String telephone) {
  final numero = NumeroCameroun.lire(telephone);
  return _ouvrir(Uri(scheme: 'tel', path: numero == null ? telephone : '+237${numero.chiffres}'));
}

/// Adresse publique d'un lien de paiement (version web de l'app).
String urlLienPaiement(String jeton) => '${SupabaseConfig.webUrl}/p/$jeton';

Future<bool> _ouvrir(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
