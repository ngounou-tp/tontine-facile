import 'package:flutter/foundation.dart';

/// Paramètres de connexion au projet Supabase, fournis au build. Deux
/// environnements en ligne, deux projets distincts — les données de test ne
/// se mélangent jamais à celles des utilisateurs :
///
/// ```
/// flutter run --dart-define-from-file=env/dev.json     # développement
/// flutter build appbundle --dart-define-from-file=env/prod.json
/// ```
///
/// avec `APP_ENV`, `SUPABASE_URL` et `SUPABASE_ANON_KEY` (clé publique :
/// elle n'ouvre rien d'elle-même, toutes les tables sont protégées par RLS).
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// `dev` ou `prod`. Sans valeur, on suppose le développement : une
  /// version de production se construit toujours avec `env/prod.json`.
  static const environnement = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  static bool get estProduction => environnement == 'prod';

  /// Lien de retour après confirmation d'email ou connexion externe
  /// (déclaré dans `supabase/config.toml`) : le lien profond de l'app sur
  /// Android et iOS, l'adresse du site sur le web.
  static String get redirectUrl => kIsWeb ? '${Uri.base.origin}/' : 'djanguibook://login-callback';

  /// Adresse publique de la version web (liens de paiement partagés aux
  /// clients sans l'application). Sur le web : le site lui-même.
  static const _webUrlConfiguree = String.fromEnvironment('APP_WEB_URL', defaultValue: 'https://djanguibook.vercel.app');

  static String get webUrl => kIsWeb ? Uri.base.origin : _webUrlConfiguree;

  static bool get estConfigure => url.isNotEmpty && anonKey.isNotEmpty;
}
