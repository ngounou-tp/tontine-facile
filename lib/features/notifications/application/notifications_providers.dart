import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/notifications_repository.dart';
import '../../../data/repositories/supabase_notifications_repository.dart';
import '../../../domain/entities/notification_app.dart';
import '../../auth/application/auth_providers.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return SupabaseNotificationsRepository(
    client: ref.watch(supabaseClientProvider),
    changes: ref.watch(tableChangesProvider),
  );
});

/// Boîte de réception du compte connecté, en direct.
final notificationsProvider = StreamProvider.autoDispose<List<NotificationApp>>((ref) {
  final uid = ref.watch(authStateProvider.select((etat) => etat.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationsRepositoryProvider).watch(uid);
});

/// Nombre de notifications non lues (pastille de la cloche).
final notificationsNonLuesProvider = Provider.autoDispose<int>((ref) {
  return ref.watch(notificationsProvider).value?.where((n) => !n.lue).length ?? 0;
});
