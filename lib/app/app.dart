import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_constants.dart';
import '../data/supabase/supabase_config.dart';
import '../l10n/l10n.dart';
import '../shared/widgets/aurora.dart';
import '../features/auth/application/auth_providers.dart';
import 'liens_entrants.dart';
import 'locale_controller.dart';
import 'router.dart';
import 'theme.dart';

class DjanguiBookApp extends ConsumerWidget {
  const DjanguiBookApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choix = ref.watch(localeControllerProvider);
    final router = ref.watch(appRouterProvider);
    // Lien « mot de passe oublié » ouvert : la session est temporaire,
    // on demande aussitôt le nouveau mot de passe.
    ref.listen(passwordRecoveryProvider, (_, suivant) {
      if (suivant.hasValue) router.go(AppRouter.nouveauMotDePassePath);
    });
    return EcouteLiensEntrants(
      router: router,
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // `null` : suivre la langue du téléphone (français, anglais, sinon
        // repli sur le français). Les composants système (sélecteur de date,
        // « Coller »…) suivent la même langue.
        locale: choix,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        localeListResolutionCallback: (preferences, _) =>
            choix ?? resolveAppLocale(preferences),
        builder: (context, child) {
          final locale = Localizations.localeOf(context);
          L10n.setLocale(locale);
          Intl.defaultLocale = locale.languageCode;
          // Hors production, un bandeau rappelle qu'on manipule des données
          // de test (projet Supabase de développement).
          // Une seule horloge pour le fond animé de toutes les pages, des
          // en-têtes et des boutons : rien ne saute d'un écran à l'autre.
          final app = AuroraHorloge(child: child!);
          if (SupabaseConfig.estProduction) return app;
          return Banner(
            message: SupabaseConfig.environnement.toUpperCase(),
            location: BannerLocation.topEnd,
            color: AppColors.danger,
            child: app,
          );
        },
        scrollBehavior: const _DefilementToutesEntrees(),
        routerConfig: router,
      ),
    );
  }
}

/// Listes déplaçables au doigt, à la souris et au pavé tactile (web et
/// ordinateur), barres de défilement du système sur ordinateur.
class _DefilementToutesEntrees extends MaterialScrollBehavior {
  const _DefilementToutesEntrees();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
