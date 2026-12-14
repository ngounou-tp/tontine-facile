import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../data/supabase/supabase_config.dart';
import 'router.dart';

/// Route de l'application pour un lien https reçu par le système (Android
/// App Links, liens universels iOS), ou `null` s'il ne nous concerne pas.
///
/// Seuls les liens de paiement `https://<site>/p/<jeton>` sont acceptés : le
/// reste (retours de connexion `djanguibook://login-callback`) est traité par
/// Supabase.
String? routeDepuisLienEntrant(Uri lien, {String webUrl = ''}) {
  final site = Uri.tryParse(webUrl.isEmpty ? SupabaseConfig.webUrl : webUrl);
  if (site == null || lien.scheme != 'https' || lien.host != site.host) return null;
  final segments = lien.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length != 2 || segments.first != 'p') return null;
  final jeton = segments[1];
  if (!RegExp(r'^[A-Za-z0-9_-]{8,128}$').hasMatch(jeton)) return null;
  return AppRouter.lienPaiementPath(jeton);
}

/// Ouvre dans l'application les liens de paiement reçus pendant qu'elle
/// tourne, et celui qui l'a lancée. Sans effet sur le web : le navigateur
/// est déjà sur la bonne page.
class EcouteLiensEntrants extends StatefulWidget {
  const EcouteLiensEntrants({required this.router, required this.child, this.liens, super.key});

  final GoRouter router;
  final Widget child;

  /// Flux des liens (tests) ; par défaut celui du système, lien de
  /// lancement compris.
  final Stream<Uri>? liens;

  @override
  State<EcouteLiensEntrants> createState() => _EcouteLiensEntrantsState();
}

class _EcouteLiensEntrantsState extends State<EcouteLiensEntrants> {
  StreamSubscription<Uri>? _abonnement;

  @override
  void initState() {
    super.initState();
    final liens = widget.liens ?? (kIsWeb ? null : AppLinks().uriLinkStream);
    _abonnement = liens?.listen((lien) {
      final route = routeDepuisLienEntrant(lien);
      if (route != null) widget.router.go(route);
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _abonnement?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
