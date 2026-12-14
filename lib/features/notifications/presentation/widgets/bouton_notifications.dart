import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../application/notifications_providers.dart';

/// Cloche des barres d'application, avec le nombre de non lues.
class BoutonNotifications extends ConsumerWidget {
  const BoutonNotifications({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nonLues = ref.watch(notificationsNonLuesProvider);
    if (context.styleAppli == StyleAppli.ios) {
      // iOS : bouton rond blanc, un point safran signale du nouveau (le
      // nombre se lit dans la liste).
      return Semantics(
        button: true,
        label: context.l10n.notificationsTitle,
        child: GestureDetector(
          onTap: () => context.push(AppRouter.notificationsPath),
          child: Container(
            width: 48,
            height: 48,
            margin: const EdgeInsets.only(right: AppSpacing.xs),
            decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
            child: Badge(
              isLabelVisible: nonLues > 0,
              smallSize: 12,
              backgroundColor: AppColors.warning,
              alignment: const AlignmentDirectional(0.45, -0.55),
              child: const Center(child: Icon(Icons.notifications_none_rounded, color: AppColors.ink, size: 24)),
            ),
          ),
        ),
      );
    }
    return IconButton(
      tooltip: context.l10n.notificationsTitle,
      onPressed: () => context.push(AppRouter.notificationsPath),
      icon: Badge(
        isLabelVisible: nonLues > 0,
        backgroundColor: AppColors.danger,
        textColor: AppColors.surface,
        label: Text(nonLues > 99 ? '99+' : '$nonLues'),
        child: Icon(nonLues > 0 ? Icons.notifications_rounded : Icons.notifications_none_rounded),
      ),
    );
  }
}
