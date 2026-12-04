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
  /// (déclaré dans `supabase/config.toml`, Android et iOS).
  static const redirectUrl = 'djanguibook://login-callback';

  static bool get estConfigure => url.isNotEmpty && anonKey.isNotEmpty;
}
