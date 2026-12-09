import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/notification_app.dart';
import '../supabase/supabase_codecs.dart';
import '../supabase/supabase_errors.dart';
import '../supabase/table_changes.dart';
import 'notifications_repository.dart';

class SupabaseNotificationsRepository implements NotificationsRepository {
  SupabaseNotificationsRepository({required this._client, required this._changes});

  final SupabaseClient _client;
  final TableChanges _changes;

  @override
  Stream<List<NotificationApp>> watch(String uid) {
    late final StreamController<List<NotificationApp>> controleur;
    StreamSubscription<void>? abonnement;
    var actif = true;

    Future<void> emettre() async {
      try {
        final lignes = await guardSupabase(
          () => _client.rest
              .from('notifications')
              .select()
              .eq('user_id', uid)
              .order('created_at', ascending: false)
              .limit(100),
        );
        if (actif) controleur.add(lignes.map(_notification).toList());
      } catch (erreur, pile) {
        if (actif) controleur.addError(erreur, pile);
      }
    }

    controleur = StreamController<List<NotificationApp>>(
      onListen: () {
        emettre();
        abonnement = _changes.watch('notifications', column: 'user_id', value: uid).listen((_) => emettre());
      },
      onCancel: () async {
        actif = false;
        await abonnement?.cancel();
      },
    );
    return controleur.stream;
  }

  @override
  Future<void> marquerLues([List<String>? ids]) =>
      guardSupabase(() => _client.rest.rpc('mark_notifications_read', params: {'p_ids': ids}));

  static DateTime? _instant(Object? valeur) => valeur == null ? null : DateTime.parse(valeur as String).toLocal();

  static NotificationApp _notification(Row ligne) => NotificationApp(
        id: ligne['id'] as String,
        type: ligne['kind'] as String,
        groupeId: ligne['group_id'] as String?,
        commandeId: ligne['order_id'] as String?,
        libelle: ligne['label'] as String?,
        montant: ligne['amount'] == null ? null : decodeInt(ligne['amount']),
        echeance: ligne['due_date'] == null ? null : decodeDate(ligne['due_date']),
        creeLe: _instant(ligne['created_at'])!,
        lueLe: _instant(ligne['read_at']),
      );
}
