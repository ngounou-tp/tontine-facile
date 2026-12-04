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
  static const _selectCommande = '*, shop_order_payments(*)';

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
          ville: ligne['town'] as String,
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

  // ---------------------------------------------------------------- client

  @override
  Future<String> demanderAchat({
    required String produitId,
    required String nomComplet,
    required NumeroCameroun telephone,
    String? message,
  }) => guardSupabase(() async {
    final id = await _db.rpc('request_purchase', params: {
      'p_product_id': produitId,
      'p_customer_name': nomComplet.trim(),
      'p_customer_phone': telephone.chiffres,
      'p_message': message?.trim(),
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
  Future<void> payerDansApplication({
    required String commandeId,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  }) => _sequestre({
        'action': 'payer',
        'commandeId': commandeId,
        'montant': montant,
        'operateur': operateur.id,
        'telephone': telephone.chiffres,
        'cleIdempotence': cleIdempotence,
      });

  @override
  Future<void> declarerPaiement({
    required String commandeId,
    required int montant,
    required DateTime datePaiement,
    required Uint8List preuve,
  }) => guardSupabase(() async {
    final chemin = '$commandeId/${const Uuid().v4()}.jpg';
    await _client.storage.from(_bucketPreuves).uploadBinary(
          chemin,
          preuve,
          fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false),
        );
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
  Future<Uint8List> preuve(String chemin) =>
      guardSupabase(() => _client.storage.from(_bucketPreuves).download(chemin));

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
  Future<void> enregistrerProduit(Produit produit) => guardSupabase(() async {
    final champs = {
      'name': produit.nom.trim(),
      'description': (produit.description?.trim().isEmpty ?? true) ? null : produit.description!.trim(),
      'price': produit.prix,
      'installments': produit.echeances,
      'periodicity': produit.periodicite.id,
      'active': produit.actif,
    };
    if (produit.id.isEmpty) {
      await _db.from('shop_products').insert({...champs, 'group_id': produit.boutiqueId});
    } else {
      await _db
          .from('shop_products')
          .update({...champs, 'updated_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', produit.id);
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
  Future<void> examinerPaiement(String paiementId, {required bool confirmer, String? motif}) => guardSupabase(
        () => _db.rpc('review_order_payment', params: {
          'p_payment_id': paiementId,
          'p_confirm': confirmer,
          'p_reason': motif?.trim(),
        }),
      );

  @override
  Future<void> signalerRemise(String commandeId) =>
      guardSupabase(() => _db.rpc('mark_order_handed_over', params: {'p_order_id': commandeId}));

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

  // ---------------------------------------------------------- développement

  @override
  Future<void> chargerDonneesDemo() => _fonction('seed-demo', const {});

  // -------------------------------------------------------------- interne

  Future<void> _sequestre(Map<String, Object?> corps) => _fonction('marketplace-escrow', corps);

  Future<void> _fonction(String nom, Map<String, Object?> corps) async {
    try {
      await _client.functions.invoke(nom, body: corps);
    } on FunctionException catch (erreur) {
      final details = erreur.details;
      final code = details is Map ? details['code'] as String? : null;
      throw switch (code) {
        'forbidden' => const ActionNonAutoriseeException(),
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
    Future<List<Commande>> lire() => guardSupabase(() async => (await requete()).map(_commande).toList());
    // Un paiement touche sa commande (déclencheur SQL) : suivre
    // `shop_orders` suffit.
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

  static Produit _produit(Row ligne) => Produit(
        id: ligne['id'] as String,
        boutiqueId: ligne['group_id'] as String,
        nom: ligne['name'] as String,
        description: ligne['description'] as String?,
        prix: decodeInt(ligne['price']),
        echeances: decodeInt(ligne['installments']),
        periodicite: PeriodiciteAchat.fromId(ligne['periodicity'] as String),
        actif: ligne['active'] as bool? ?? true,
      );

  static DateTime? _instant(Object? valeur) => valeur == null ? null : DateTime.parse(valeur as String).toLocal();

  static Commande _commande(Row ligne) {
    final paiements = [
      for (final p in (ligne['shop_order_payments'] as List? ?? const []).cast<Row>())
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
        ),
    ]..sort((a, b) => b.creeLe.compareTo(a.creeLe));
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
    );
  }
}
