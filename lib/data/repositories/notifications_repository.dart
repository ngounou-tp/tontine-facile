import '../../domain/entities/notification_app.dart';

/// Boîte de réception du compte connecté (rappels d'échéance, demandes,
/// paiements, pénalités, versements…), écrite par le serveur.
abstract interface class NotificationsRepository {
  /// Les plus récentes d'abord (100 au plus), en direct.
  Stream<List<NotificationApp>> watch(String uid);

  /// Marque comme lues [ids], ou toutes si `null`.
  Future<void> marquerLues([List<String>? ids]);
}
