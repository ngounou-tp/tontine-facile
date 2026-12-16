import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

/// En-tête à onglets (Commandes, Collecte d'un tour) : bleu nuit, titre et
/// onglets en blanc, l'onglet actif souligné de safran. Les onglets se
/// lisent d'un coup d'œil, quel que soit le fond de la page.
PreferredSizeWidget enTeteAOnglets({
  required String titre,
  required List<Widget> onglets,
  Widget? leading,
  bool automaticallyImplyLeading = true,
  List<Widget>? actions,
}) {
  return AppBar(
    backgroundColor: AppColors.ink,
    foregroundColor: AppColors.surface,
    surfaceTintColor: Colors.transparent,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    iconTheme: const IconThemeData(color: AppColors.surface),
    actionsIconTheme: const IconThemeData(color: AppColors.surface),
    titleTextStyle: const TextStyle(
      color: AppColors.surface,
      fontFamily: AppTypography.famille,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    automaticallyImplyLeading: automaticallyImplyLeading,
    leading: leading,
    title: Text(titre, maxLines: 1, overflow: TextOverflow.ellipsis),
    actions: actions,
    bottom: TabBar(
      labelColor: AppColors.surface,
      unselectedLabelColor: AppColors.onInkMuted,
      indicatorColor: AppColors.accent,
      indicatorWeight: 3,
      dividerColor: Colors.transparent,
      tabs: onglets,
    ),
  );
}
