import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../l10n/l10n.dart';
import '../../application/notifications_providers.dart';

/// Cloche des barres d'application, avec le nombre de non lues.
class BoutonNotifications extends ConsumerWidget {
  const BoutonNotifications({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nonLues = ref.watch(notificationsNonLuesProvider);
    return IconButton(
      tooltip: context.l10n.notificationsTitle,
      onPressed: () => context.push(AppRouter.notificationsPath),
      icon: Badge(
        isLabelVisible: nonLues > 0,
        backgroundColor: AppColors.accent,
        textColor: AppColors.ink,
        label: Text(nonLues > 99 ? '99+' : '$nonLues'),
        child: Icon(nonLues > 0 ? Icons.notifications_rounded : Icons.notifications_none_rounded),
      ),
    );
  }
}
