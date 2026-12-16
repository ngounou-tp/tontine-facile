import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/caisse_tontine.dart';
import '../../domain/entities/marche.dart' show ResultatPaiement;
import '../../domain/enums/operateur_mobile_money.dart';
import '../../domain/value_objects/numero_cameroun.dart';
import '../supabase/supabase_codecs.dart';
import '../supabase/supabase_errors.dart';
import '../supabase/table_changes.dart';
import 'caisse_tontine_repository.dart';

class SupabaseCaisseTontineRepository implements CaisseTontineRepository {
  SupabaseCaisseTontineRepository({required this._client, required this._changes});

  final SupabaseClient _client;
  final TableChanges _changes;

  PostgrestClient get _db => _client.rest;

  @override
  Future<ResultatPaiement> cotiser({
    required String tourId,
    required String nomId,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  }) async {
    final reponse = await _fonction({
      'action': 'cotiser',
      'tourId': tourId,
      'nomId': nomId,
      'montant': montant,
      'operateur': operateur.id,
      'telephone': telephone.chiffres,
      'cleIdempotence': cleIdempotence,
    });
    return ResultatPaiement(enAttente: reponse is Map && reponse['enAttente'] == true);
  }

  @override
  Future<StatutSuiviPaiement> suivrePaiement(String cleIdempotence) async {
    final reponse = await _fonction({'action': 'suivre', 'cleIdempotence': cleIdempotence});
    return StatutSuiviPaiement.fromId(reponse is Map ? reponse['statut'] as String? : null);
  }

  @override
  Future<List<CagnotteTour>> cagnottes(String groupeId) => guardSupabase(() async {
    final lignes = await _db.rpc('tontine_pots', params: {'p_group_id': groupeId}) as List;
    return [
      for (final l in lignes.cast<Row>())
        CagnotteTour(
          tourId: l['turn_id'] as String,
          collecte: decodeInt(l['collected']),
          verse: decodeInt(l['paid_out']),
          enAttente: decodeInt(l['pending']),
        ),
    ];
  });

  @override
  Stream<List<VersementTontine>> watchVersements(String groupeId) {
    late final StreamController<List<VersementTontine>> controleur;
    StreamSubscription<void>? abonnement;
    var actif = true;

    Future<void> emettre() async {
      try {
        final lignes = await guardSupabase(
          () => _db.from('tontine_payouts').select().eq('group_id', groupeId).order('created_at', ascending: false),
        );
        if (actif) controleur.add(lignes.map(_versement).toList());
      } catch (erreur, pile) {
        if (actif) controleur.addError(erreur, pile);
      }
    }

    controleur = StreamController<List<VersementTontine>>(
      onListen: () {
        emettre();
        abonnement = _changes.watch('tontine_payouts', column: 'group_id', value: groupeId).listen((_) => emettre());
      },
      onCancel: () async {
        actif = false;
        await abonnement?.cancel();
      },
    );
    return controleur.stream;
  }

  @override
  Future<NumeroVersement?> monNumero(String groupeId, String uid) => guardSupabase(() async {
    final ligne = await _db
        .from('group_members')
        .select('payout_operator, payout_phone')
        .eq('group_id', groupeId)
        .eq('user_id', uid)
        .maybeSingle();
    final operateur = ligne?['payout_operator'] as String?;
    final telephone = ligne?['payout_phone'] as String?;
    if (operateur == null || telephone == null) return null;
    return NumeroVersement(operateur: OperateurMobileMoney.fromId(operateur), telephone: telephone);
  });

  @override
  Future<void> definirMonNumero(String groupeId, NumeroVersement? numero) => guardSupabase(
        () => _db.rpc('set_my_payout_number', params: {
          'p_group_id': groupeId,
          'p_operator': numero?.operateur.id,
          'p_phone': numero?.telephone,
        }),
      );

  @override
  Future<int> preparerVersement(String tourId) =>
      guardSupabase(() async => decodeInt(await _db.rpc('request_turn_payout', params: {'p_turn_id': tourId})));

  @override
  Future<void> annulerVersement(String versementId) =>
      guardSupabase(() => _db.rpc('cancel_turn_payout', params: {'p_payout_id': versementId}));

  @override
  Future<void> approuverVersement(String versementId) => _fonction({'action': 'verser', 'versementId': versementId});

  Future<Object?> _fonction(Map<String, Object?> corps) async {
    try {
      return (await _client.functions.invoke('tontine-payments', body: corps)).data;
    } on FunctionException catch (erreur) {
      final details = erreur.details;
      final code = details is Map ? details['code'] as String? : null;
      throw switch (code) {
        'forbidden' || 'second_approval_required' => ActionNonAutoriseeException(code),
        'sign_in_required' => const SignInRequiredException(),
        null || 'internal_error' => NetworkException('tontine-payments: ${erreur.status}'),
        final code => DonneesInvalidesException(code),
      };
    } catch (erreur, pile) {
      Error.throwWithStackTrace(mapSupabaseError(erreur), pile);
    }
  }

  static VersementTontine _versement(Row l) => VersementTontine(
        id: l['id'] as String,
        tourId: l['turn_id'] as String,
        beneficiaireMembreId: l['beneficiary_member_id'] as String,
        montant: decodeInt(l['amount']),
        operateur: OperateurMobileMoney.fromId(l['operator'] as String),
        telephone: l['phone'] as String,
        statut: StatutVersementTontine.fromId(l['status'] as String),
        demandePar: l['requested_by'] as String,
        approuvePar: l['approved_by'] as String?,
        reference: l['payout_reference'] as String?,
        creeLe: DateTime.parse(l['created_at'] as String).toLocal(),
        decideLe: l['decided_at'] == null ? null : DateTime.parse(l['decided_at'] as String).toLocal(),
      );
}
