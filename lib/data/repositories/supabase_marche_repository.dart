import 'dart:async';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/entities/marche.dart';
import '../../domain/enums/categorie_boutique.dart';
import '../../domain/enums/operateur_mobile_money.dart';
import '../../domain/value_objects/numero_cameroun.dart';
import '../supabase/supabase_codecs.dart';
import '../supabase/supabase_errors.dart';
import '../supabase/table_changes.dart';
import 'marche_repository.dart';

class SupabaseMarcheRepository implements MarcheRepository {
  SupabaseMarcheRepository({required this._client, required this._changes});

  final SupabaseClient _client;
  final TableChanges _changes;

  PostgrestClient get _db => _client.rest;
  static const _bucketPreuves = 'order-proofs';
  static const _bucketPhotos = 'product-photos';

  /// Une commande et tout ce qui s'y rattache. Pénalités, rééchelonnements
  /// et intentions touchent leur commande (déclencheurs SQL) : suivre
  /// `shop_orders` en temps réel suffit.
  static const _selectCommande =
      '*, shop_order_payments(*), shop_order_fees(*), shop_order_reschedules(*), payment_intents(id, amount, status, created_at, failure_code)';

  // ------------------------------------------------------------ catalogue

  @override
  Future<List<BoutiqueMarche>> boutiques() => guardSupabase(() async {
    final lignes = await _db.rpc('marketplace_shops') as List;
    return [
      for (final ligne in lignes.cast<Row>())
        BoutiqueMarche(
          id: ligne['group_id'] as String,
          nom: ligne['name'] as String,
          categorie: CategorieBoutique.fromId(ligne['category'] as String),
          autresCategories: categoriesFromRow(ligne['categories']).skip(1).toList(),
          ville: ligne['town'] as String,
          quartier: ligne['neighborhood'] as String?,
          description: ligne['description'] as String?,
          telephone: ligne['contact_phone'] as String,
          nombreProduits: decodeInt(ligne['products_count']),
          prixMin: decodeInt(ligne['min_price']),
        ),
    ];
  });

  @override
  Future<List<Produit>> produits(String boutiqueId) => guardSupabase(() async {
    final lignes = await _db
        .from('shop_products')
        .select()
        .eq('group_id', boutiqueId)
        .eq('active', true)
        .order('price');
    return lignes.map(_produit).toList();
  });

  @override
  Future<Uint8List> photoProduit(String chemin) =>
      guardSupabase(() => _client.storage.from(_bucketPhotos).download(chemin));

  // ---------------------------------------------------------------- client

  @override
  Future<String> demanderAchat({
    required String produitId,
    required String nomComplet,
    required NumeroCameroun telephone,
    required bool accepterConditions,
    String? message,
  }) => guardSupabase(() async {
    final id = await _db.rpc('request_purchase', params: {
      'p_product_id': produitId,
      'p_customer_name': nomComplet.trim(),
      'p_customer_phone': telephone.chiffres,
      'p_message': message?.trim(),
      'p_accept_terms': accepterConditions,
    });
    return id as String;
  });

  @override
  Stream<List<Commande>> watchMesAchats(String uid) => _suivre(
        () => _db.from('shop_orders').select(_selectCommande).eq('customer_id', uid).order('created_at', ascending: false),
        colonne: 'customer_id',
        valeur: uid,
      );

  @override
  Future<void> annulerDemande(String commandeId) =>
      guardSupabase(() => _db.rpc('cancel_purchase_request', params: {'p_order_id': commandeId}));

  @override
  Future<ResultatPaiement> payerDansApplication({
    required String commandeId,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  }) async {
    final reponse = await _fonction('marketplace-escrow', {
      'action': 'payer',
      'commandeId': commandeId,
      'montant': montant,
      'operateur': operateur.id,
      'telephone': telephone.chiffres,
      'cleIdempotence': cleIdempotence,
    });
    return _resultat(reponse);
  }

  @override
  Future<void> declarerPaiement({
    required String commandeId,
    required int montant,
    required DateTime datePaiement,
    required Uint8List preuve,
  }) => guardSupabase(() async {
    final chemin = '$commandeId/${const Uuid().v4()}.jpg';
    await _envoyer(_bucketPreuves, chemin, preuve);
    await _db.rpc('declare_order_payment', params: {
      'p_order_id': commandeId,
      'p_amount': montant,
      'p_payment_date': encodeDate(datePaiement),
      'p_proof_path': chemin,
    });
  });

  @override
  Future<void> confirmerReception(String commandeId) => _sequestre({'action': 'liberer', 'commandeId': commandeId});

  @override
  Future<void> signalerProbleme(String commandeId, String motif) => guardSupabase(
        () => _db.rpc('report_order_problem', params: {'p_order_id': commandeId, 'p_reason': motif.trim()}),
      );

  @override
  Future<void> leverProbleme(String commandeId) =>
      guardSupabase(() => _db.rpc('withdraw_order_problem', params: {'p_order_id': commandeId}));

  @override
  Future<RepartitionAbandon> abandonner(String commandeId, String motif) async {
    final reponse = await _fonction('marketplace-escrow', {
      'action': 'abandonner',
      'commandeId': commandeId,
      'motif': motif.trim(),
    });
    final donnees = reponse is Map ? reponse : const {};
    final remboursements = (donnees['remboursements'] as List? ?? const [])
        .cast<Map>()
        .fold<int>(0, (total, r) => total + decodeInt(r['montant']));
    return RepartitionAbandon(
      retenue: decodeInt(donnees['retenue'] ?? 0),
      rembourse: remboursements,
      remboursementDu: decodeInt(donnees['remboursementDu'] ?? 0),
      avoir: decodeInt(donnees['avoir'] ?? 0),
    );
  }

  @override
  Future<void> contesterPenalite(String penaliteId, String motif) => guardSupabase(
        () => _db.rpc('contest_fee', params: {'p_fee_id': penaliteId, 'p_reason': motif.trim()}),
      );

  @override
  Future<void> repondreReechelonnement(String reechelonnementId, {required bool accepter}) => guardSupabase(
        () => _db.rpc('respond_reschedule', params: {'p_reschedule_id': reechelonnementId, 'p_accept': accepter}),
      );

  @override
  Future<Uint8List> preuve(String chemin) =>
      guardSupabase(() => _client.storage.from(_bucketPreuves).download(chemin));

  // ------------------------------------------- lien de paiement (sans compte)

  @override
  Future<CommandeLien> commandeLien(String jeton) => guardSupabase(() async {
    final ligne = await _db.rpc('link_order', params: {'p_token': jeton}) as Map;
    return _commandeLien(Map<String, dynamic>.from(ligne));
  });

  @override
  Future<void> accepterLien(String jeton) => guardSupabase(() => _db.rpc('link_accept', params: {'p_token': jeton}));

  @override
  Future<ResultatPaiement> payerParLien({
    required String jeton,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  }) async {
    final reponse = await _fonction('payment-link', {
      'action': 'payer',
      'jeton': jeton,
      'montant': montant,
      'operateur': operateur.id,
      'telephone': telephone.chiffres,
      'cleIdempotence': cleIdempotence,
    });
    return _resultat(reponse);
  }

  @override
  Future<EtatPaiements> etatPaiements() async =>
      EtatPaiements.depuisJson(await _fonction('payment-link', const {'action': 'etat'}));

  @override
  Future<void> repondreReechelonnementLien(String jeton, String reechelonnementId, {required bool accepter}) =>
      guardSupabase(
        () => _db.rpc('link_respond_reschedule', params: {
          'p_token': jeton,
          'p_reschedule_id': reechelonnementId,
          'p_accept': accepter,
        }),
      );

  @override
  Future<String> rattacherCommande(String jeton) =>
      guardSupabase(() async => await _db.rpc('claim_order', params: {'p_token': jeton}) as String);

  // -------------------------------------------------------------- boutique

  @override
  Stream<List<Produit>> watchProduitsBoutique(String boutiqueId) {
    Future<List<Produit>> lire() => guardSupabase(() async {
      final lignes = await _db.from('shop_products').select().eq('group_id', boutiqueId).order('created_at');
      return lignes.map(_produit).toList();
    });
    return _flux(lire, [('shop_products', 'group_id', boutiqueId)]);
  }

  @override
  Future<void> enregistrerProduit(Produit produit, {Uint8List? photo}) => guardSupabase(() async {
    String? nouvellePhoto;
    if (photo != null) {
      nouvellePhoto = '${produit.boutiqueId}/${const Uuid().v4()}.jpg';
      await _envoyer(_bucketPhotos, nouvellePhoto, photo);
    }
    final conditions = produit.conditions;
    final champs = {
      'name': produit.nom.trim(),
      'description': (produit.description?.trim().isEmpty ?? true) ? null : produit.description!.trim(),
      'price': produit.prix,
      'installments': produit.echeances,
      'periodicity': produit.periodicite.id,
      'active': produit.actif,
      'deposit': conditions.acompte,
      'late_fee': conditions.penaliteRetard,
      'grace_days': conditions.joursGrace,
      'cancellation_policy': conditions.politique.id,
      'cancellation_fee_percent': conditions.pourcentageFrais,
      'photo_path': ?nouvellePhoto,
      'category': produit.categorie?.id,
      'availability': produit.disponibilite.id,
      'warranty_months': produit.garantieMois,
      'delivery': (produit.livraison?.trim().isEmpty ?? true) ? null : produit.livraison!.trim(),
    };
    if (produit.id.isEmpty) {
      await _db.from('shop_products').insert({...champs, 'group_id': produit.boutiqueId});
    } else {
      await _db
          .from('shop_products')
          .update({...champs, 'updated_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', produit.id);
    }
    // L'ancienne photo n'est plus référencée : on la retire (sans bloquer).
    final ancienne = produit.cheminPhoto;
    if (nouvellePhoto != null && ancienne != null) {
      unawaited(_client.storage.from(_bucketPhotos).remove([ancienne]).then((_) {}, onError: (_) {}));
    }
  });

  @override
  Future<void> supprimerProduit(String produitId) => guardSupabase(() async {
    try {
      await _db.from('shop_products').delete().eq('id', produitId);
    } on PostgrestException catch (erreur) {
      // Déjà commandé : la clé étrangère des commandes le protège.
      if (erreur.code == '23503') throw const DonneesInvalidesException('product_has_orders');
      rethrow;
    }
  });

  @override
  Stream<List<Commande>> watchCommandesBoutique(String boutiqueId) => _suivre(
        () => _db.from('shop_orders').select(_selectCommande).eq('group_id', boutiqueId).order('created_at', ascending: false),
        colonne: 'group_id',
        valeur: boutiqueId,
      );

  @override
  Future<void> repondreDemande(String commandeId, {required bool accepter, String? motif}) => guardSupabase(
        () => _db.rpc('respond_purchase_request', params: {
          'p_order_id': commandeId,
          'p_accept': accepter,
          'p_reason': motif?.trim(),
        }),
      );

  @override
  Future<String> creerVente({
    required String produitId,
    required String nomClient,
    required NumeroCameroun telephone,
    String? message,
  }) => guardSupabase(() async {
    final id = await _db.rpc('create_shop_sale', params: {
      'p_product_id': produitId,
      'p_customer_name': nomClient.trim(),
      'p_customer_phone': telephone.chiffres,
      'p_message': message?.trim(),
    });
    return id as String;
  });

  @override
  Future<String> lienPaiement(String commandeId) =>
      guardSupabase(() async => await _db.rpc('share_payment_link', params: {'p_order_id': commandeId}) as String);

  @override
  Future<void> annulerVente(String commandeId) =>
      guardSupabase(() => _db.rpc('cancel_shop_sale', params: {'p_order_id': commandeId}));

  @override
  Future<void> examinerPaiement(String paiementId, {required bool confirmer, String? motif}) => guardSupabase(
        () => _db.rpc('review_order_payment', params: {
          'p_payment_id': paiementId,
          'p_confirm': confirmer,
          'p_reason': motif?.trim(),
        }),
      );

  @override
  Future<void> enregistrerEspeces(String commandeId, {required int montant, required DateTime date, String? note}) =>
      guardSupabase(
        () => _db.rpc('record_cash_payment', params: {
          'p_order_id': commandeId,
          'p_amount': montant,
          'p_payment_date': encodeDate(date),
          'p_note': note?.trim(),
        }),
      );

  @override
  Future<void> signalerRemise(String commandeId, {Uint8List? photo}) => guardSupabase(() async {
    String? chemin;
    if (photo != null) {
      chemin = '$commandeId/remise-${const Uuid().v4()}.jpg';
      await _envoyer(_bucketPreuves, chemin, photo);
    }
    await _db.rpc('mark_order_handed_over', params: {'p_order_id': commandeId, 'p_photo_path': chemin});
  });

  @override
  Future<void> repondreProbleme(String commandeId, String reponse) => guardSupabase(
        () => _db.rpc('answer_order_problem', params: {'p_order_id': commandeId, 'p_answer': reponse.trim()}),
      );

  @override
  Future<void> deciderPenalite(String penaliteId, {required bool lever, String? reponse}) => guardSupabase(
        () => _db.rpc('resolve_fee', params: {'p_fee_id': penaliteId, 'p_waive': lever, 'p_answer': reponse?.trim()}),
      );

  @override
  Future<void> proposerReechelonnement(
    String commandeId, {
    required int echeances,
    required PeriodiciteAchat periodicite,
    required DateTime premiereEcheance,
    String? note,
  }) => guardSupabase(
        () => _db.rpc('propose_reschedule', params: {
          'p_order_id': commandeId,
          'p_installments': echeances,
          'p_periodicity': periodicite.id,
          'p_first_due_date': encodeDate(premiereEcheance),
          'p_note': note?.trim(),
        }),
      );

  @override
  Future<void> annulerCommande(String commandeId, String motif) =>
      _sequestre({'action': 'annuler', 'commandeId': commandeId, 'motif': motif.trim()});

  @override
  Future<void> definirVisibilite(String boutiqueId, {required bool publiee}) => guardSupabase(
        () => _db.from('shop_profiles').update({'listed': publiee}).eq('group_id', boutiqueId),
      );

  @override
  Future<bool> estPubliee(String boutiqueId) => guardSupabase(() async {
    final ligne = await _db.from('shop_profiles').select('listed').eq('group_id', boutiqueId).maybeSingle();
    return ligne?['listed'] as bool? ?? false;
  });

  // -------------------------------------------------------------- interne

  Future<void> _envoyer(String bucket, String chemin, Uint8List octets) => _client.storage.from(bucket).uploadBinary(
        chemin,
        octets,
        fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false),
      );

  Future<void> _sequestre(Map<String, Object?> corps) => _fonction('marketplace-escrow', corps);

  static ResultatPaiement _resultat(Object? reponse) =>
      ResultatPaiement(enAttente: reponse is Map && reponse['enAttente'] == true);

  Future<Object?> _fonction(String nom, Map<String, Object?> corps) async {
    try {
      final reponse = await _client.functions.invoke(nom, body: corps);
      return reponse.data;
    } on FunctionException catch (erreur) {
      final details = erreur.details;
      final code = details is Map ? details['code'] as String? : null;
      throw switch (code) {
        'forbidden' || 'second_approval_required' => ActionNonAutoriseeException(code),
        'sign_in_required' => const SignInRequiredException(),
        null || 'internal_error' => NetworkException('$nom: ${erreur.status}'),
        final code => DonneesInvalidesException(code),
      };
    } catch (erreur, pile) {
      Error.throwWithStackTrace(mapSupabaseError(erreur), pile);
    }
  }

  Stream<List<Commande>> _suivre(
    PostgrestTransformBuilder<List<Row>> Function() requete, {
    required String colonne,
    required String valeur,
  }) {
    Future<List<Commande>> lire() => guardSupabase(() async => (await requete()).map(commandeDepuisLigne).toList());
    return _flux(lire, [('shop_orders', colonne, valeur)]);
  }

  Stream<T> _flux<T>(Future<T> Function() lire, List<(String, String, String)> tables) {
    late final StreamController<T> controleur;
    final abonnements = <StreamSubscription<void>>[];
    var actif = true;

    Future<void> emettre() async {
      try {
        final valeur = await lire();
        if (actif) controleur.add(valeur);
      } catch (erreur, pile) {
        if (actif) controleur.addError(erreur, pile);
      }
    }

    controleur = StreamController<T>(
      onListen: () {
        emettre();
        for (final (table, colonne, valeur) in tables) {
          abonnements.add(_changes.watch(table, column: colonne, value: valeur).listen((_) => emettre()));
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

  static ConditionsPlan _conditions(Map ligne) => ConditionsPlan(
        acompte: decodeInt(ligne['deposit'] ?? 0),
        penaliteRetard: decodeInt(ligne['late_fee'] ?? 0),
        joursGrace: decodeInt(ligne['grace_days'] ?? 0),
        politique: PolitiqueAnnulation.fromId(ligne['cancellation_policy'] as String?),
        pourcentageFrais: decodeInt(ligne['cancellation_fee_percent'] ?? 0),
      );

  static Produit _produit(Row ligne) => Produit(
        id: ligne['id'] as String,
        boutiqueId: ligne['group_id'] as String,
        nom: ligne['name'] as String,
        description: ligne['description'] as String?,
        prix: decodeInt(ligne['price']),
        echeances: decodeInt(ligne['installments']),
        periodicite: PeriodiciteAchat.fromId(ligne['periodicity'] as String),
        actif: ligne['active'] as bool? ?? true,
        conditions: _conditions(ligne),
        cheminPhoto: ligne['photo_path'] as String?,
        categorie: ligne['category'] == null ? null : CategorieBoutique.fromId(ligne['category'] as String),
        disponibilite: DisponibiliteProduit.fromId(ligne['availability'] as String?),
        garantieMois: ligne['warranty_months'] == null ? null : decodeInt(ligne['warranty_months']),
        livraison: ligne['delivery'] as String?,
      );

  static DateTime? _instant(Object? valeur) => valeur == null ? null : DateTime.parse(valeur as String).toLocal();

  static List<Row> _liste(Object? valeur) => (valeur as List? ?? const []).cast<Row>();

  /// Ligne `shop_orders` (avec ses tables liées) → [Commande]. Public pour
  /// les tests du décodage.
  static Commande commandeDepuisLigne(Row ligne) {
    final paiements = [
      for (final p in _liste(ligne['shop_order_payments']))
        PaiementCommande(
          id: p['id'] as String,
          commandeId: p['order_id'] as String,
          montant: decodeInt(p['amount']),
          mode: ModePaiement.fromId(p['method'] as String),
          statut: StatutPaiementCommande.fromId(p['status'] as String),
          datePaiement: decodeDate(p['payment_date']),
          creeLe: _instant(p['created_at'])!,
          operateur: p['operator'] == null ? null : OperateurMobileMoney.fromId(p['operator'] as String),
          referenceFournisseur: p['provider_reference'] as String?,
          cheminPreuve: p['proof_path'] as String?,
          motifContestation: p['dispute_reason'] as String?,
          numeroRecu: p['receipt_number'] == null ? null : decodeInt(p['receipt_number']),
          note: p['note'] as String?,
          montantRembourse: decodeInt(p['refunded_amount'] ?? 0),
        ),
    ]..sort((a, b) => b.creeLe.compareTo(a.creeLe));
    final penalites = [
      for (final f in _liste(ligne['shop_order_fees']))
        PenaliteCommande(
          id: f['id'] as String,
          echeance: decodeInt(f['installment']),
          montant: decodeInt(f['amount']),
          statut: StatutPenalite.fromId(f['status'] as String),
          motifContestation: f['dispute_reason'] as String?,
          reponse: f['answer'] as String?,
          creeLe: _instant(f['created_at'])!,
        ),
    ]..sort((a, b) => a.echeance.compareTo(b.echeance));
    final reechelonnements = [
      for (final r in _liste(ligne['shop_order_reschedules']))
        Reechelonnement(
          id: r['id'] as String,
          echeances: decodeInt(r['installments']),
          periodicite: PeriodiciteAchat.fromId(r['periodicity'] as String),
          premiereEcheance: decodeDate(r['first_due_date']),
          note: r['note'] as String?,
          statut: StatutReechelonnement.fromId(r['status'] as String),
          creeLe: _instant(r['created_at'])!,
        ),
    ]..sort((a, b) => b.creeLe.compareTo(a.creeLe));
    final intentions = [
      for (final i in _liste(ligne['payment_intents']))
        IntentionPaiement(
          id: i['id'] as String,
          montant: decodeInt(i['amount']),
          statut: StatutIntention.fromId(i['status'] as String),
          creeLe: _instant(i['created_at'])!,
          codeEchec: i['failure_code'] as String?,
        ),
    ];
    final abandonneePar = ligne['abandoned_by'] as String?;
    return Commande(
      id: ligne['id'] as String,
      boutiqueId: ligne['group_id'] as String,
      produitId: ligne['product_id'] as String,
      clientId: ligne['customer_id'] as String?,
      nomClient: ligne['customer_name'] as String,
      telephoneClient: ligne['customer_phone'] as String,
      nomBoutique: ligne['shop_name'] as String,
      telephoneBoutique: ligne['shop_phone'] as String,
      nomProduit: ligne['product_name'] as String,
      total: decodeInt(ligne['total_amount']),
      echeances: decodeInt(ligne['installments']),
      periodicite: PeriodiciteAchat.fromId(ligne['periodicity'] as String),
      statut: StatutCommande.fromId(ligne['status'] as String),
      message: ligne['message'] as String?,
      motif: ligne['reason'] as String?,
      premiereEcheance: ligne['first_due_date'] == null ? null : decodeDate(ligne['first_due_date']),
      remiseSignaleeLe: _instant(ligne['handed_over_at']),
      creeLe: _instant(ligne['created_at'])!,
      decideeLe: _instant(ligne['decided_at']),
      cloturee: _instant(ligne['closed_at']),
      paiements: paiements,
      conditions: _conditions(ligne),
      conditionsAccepteesLe: _instant(ligne['terms_accepted_at']),
      origine: OrigineCommande.fromId(ligne['origin'] as String?),
      jetonLien: ligne['pay_token'] as String?,
      baseEcheancier: decodeInt(ligne['schedule_base'] ?? 0),
      reechelonneeLe: _instant(ligne['rescheduled_at']),
      cheminPhotoRemise: ligne['handover_photo_path'] as String?,
      reponseProbleme: ligne['problem_answer'] as String?,
      retenue: decodeInt(ligne['retained_amount'] ?? 0),
      avoir: decodeInt(ligne['credit_amount'] ?? 0),
      remboursementDu: decodeInt(ligne['refund_due'] ?? 0),
      abandonneePar: abandonneePar == null ? null : OrigineCommande.fromId(abandonneePar),
      penalites: penalites,
      reechelonnements: reechelonnements,
      intentions: intentions,
    );
  }

  static CommandeLien _commandeLien(Row ligne) {
    final r = ligne['reschedule'] as Map?;
    return CommandeLien(
      id: ligne['id'] as String,
      statut: StatutCommande.fromId(ligne['status'] as String),
      origine: OrigineCommande.fromId(ligne['origin'] as String?),
      nomBoutique: ligne['shop_name'] as String,
      telephoneBoutique: ligne['shop_phone'] as String,
      nomProduit: ligne['product_name'] as String,
      nomClient: ligne['customer_name'] as String,
      total: decodeInt(ligne['total_amount']),
      echeances: decodeInt(ligne['installments']),
      periodicite: PeriodiciteAchat.fromId(ligne['periodicity'] as String),
      conditions: _conditions(ligne),
      conditionsAccepteesLe: _instant(ligne['terms_accepted_at']),
      premiereEcheance: ligne['first_due_date'] == null ? null : decodeDate(ligne['first_due_date']),
      baseEcheancier: decodeInt(ligne['schedule_base'] ?? 0),
      reechelonnee: ligne['rescheduled_at'] != null,
      du: decodeInt(ligne['due']),
      paye: decodeInt(ligne['paid']),
      payable: decodeInt(ligne['payable']),
      enCoursFournisseur: decodeInt(ligne['pending'] ?? 0),
      reechelonnement: r == null
          ? null
          : Reechelonnement(
              id: r['id'] as String,
              echeances: decodeInt(r['installments']),
              periodicite: PeriodiciteAchat.fromId(r['periodicity'] as String),
              premiereEcheance: decodeDate(r['first_due_date']),
              note: r['note'] as String?,
              statut: StatutReechelonnement.propose,
              creeLe: DateTime.now(),
            ),
    );
  }
}
