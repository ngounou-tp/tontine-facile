import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/boutique.dart';
import '../supabase/supabase_codecs.dart';
import '../supabase/supabase_errors.dart';
import '../supabase/table_changes.dart';
import 'boutique_repository.dart';

class SupabaseBoutiqueRepository implements BoutiqueRepository {
  SupabaseBoutiqueRepository({required this._db, required this._changes});

  final PostgrestClient _db;
  final TableChanges _changes;

  @override
  Future<Boutique?> getBoutique(String groupeId) => guardSupabase(() async {
    final groupe = await _db.from('groups').select('id, name').eq('id', groupeId).maybeSingle();
    if (groupe == null) return null;
    final profil = await _db.from('shop_profiles').select().eq('group_id', groupeId).maybeSingle();
    if (profil == null) return null;
    // Vide pour un client : la RLS réserve le versement au bureau.
    final versement = await _db.from('shop_payout_accounts').select().eq('group_id', groupeId).maybeSingle();
    return boutiqueFromRows(groupe, profil, versement);
  });

  @override
  Stream<Boutique?> watchBoutique(String groupeId) {
    late final StreamController<Boutique?> controleur;
    final abonnements = <StreamSubscription<void>>[];
    var actif = true;

    Future<void> emettre() async {
      try {
        final boutique = await getBoutique(groupeId);
        if (actif) controleur.add(boutique);
      } catch (error, stackTrace) {
        if (actif) controleur.addError(error, stackTrace);
      }
    }

    controleur = StreamController<Boutique?>(
      onListen: () {
        emettre();
        for (final (table, colonne) in const [
          ('groups', 'id'),
          ('shop_profiles', 'group_id'),
          ('shop_payout_accounts', 'group_id'),
        ]) {
          abonnements.add(_changes.watch(table, column: colonne, value: groupeId).listen((_) => emettre()));
        }
      },
      onCancel: () async {
        actif = false;
        for (final abonnement in abonnements) {
          await abonnement.cancel();
        }
      },
    );
    return controleur.stream;
  }

  @override
  Future<void> definirVersement(String groupeId, CompteVersement compte) => guardSupabase(() async {
    await _db.rpc(
      'set_shop_payout',
      params: {
        'p_group_id': groupeId,
        'p_operator': compte.operateur.id,
        'p_phone': compte.numero.chiffres,
        'p_holder_name': compte.titulaire.trim(),
      },
    );
  });
}
