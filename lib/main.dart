import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/errors/politique_reessai.dart';
import 'data/supabase/supabase_config.dart';
import 'features/onboarding/application/onboarding_provider.dart';

Future<void> main() async {
  // Web : adresses propres (`/p/<jeton>`, pas `/#/p/<jeton>`) — les liens
  // de paiement partagés par WhatsApp et les retours de connexion en
  // dépendent. Sans effet sur mobile et ordinateur.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();

  // Sans configuration serveur (build lancé sans --dart-define), l'app
  // démarre quand même et affiche une erreur explicite à la connexion
  // plutôt que de planter (voir `supabaseClientProvider`).
  if (SupabaseConfig.estConfigure) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
      authOptions: const FlutterAuthClientOptions(authFlowType: AuthFlowType.pkce),
    );
  }
  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      retry: politiqueReessai,
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const DjanguiBookApp(),
    ),
  );
}
