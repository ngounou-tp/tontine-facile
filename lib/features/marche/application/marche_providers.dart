import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/marche_repository.dart';
import '../../../data/repositories/supabase_marche_repository.dart';
import '../../../data/supabase/supabase_config.dart';
import '../../../domain/entities/marche.dart';
import '../../../domain/services/statistiques_boutique.dart';
import '../../auth/application/auth_providers.dart';

final marcheRepositoryProvider = Provider<MarcheRepository>((ref) {
  return SupabaseMarcheRepository(
    client: ref.watch(supabaseClientProvider),
    changes: ref.watch(tableChangesProvider),
  );
});

// ------------------------------------------------------------------ client

/// Boutiques du marché ; rechargées à chaque ouverture de l'écran.
final boutiquesMarcheProvider = FutureProvider.autoDispose<List<BoutiqueMarche>>((ref) {
  return ref.watch(marcheRepositoryProvider).boutiques();
});

final produitsMarcheProvider = FutureProvider.autoDispose.family<List<Produit>, String>((ref, boutiqueId) {
  return ref.watch(marcheRepositoryProvider).produits(boutiqueId);
});

/// Un équipement du catalogue, avec la boutique qui le vend.
typedef ArticleMarche = ({BoutiqueMarche boutique, Produit produit});

/// Catalogue du marché : les équipements de toutes les boutiques, du moins
/// cher au plus cher. Les boutiques sont chargées en parallèle ; une boutique
/// sans produit n'est pas interrogée.
final catalogueMarcheProvider = FutureProvider.autoDispose<List<ArticleMarche>>((ref) async {
  final depot = ref.watch(marcheRepositoryProvider);
  final boutiques = await ref.watch(boutiquesMarcheProvider.future);
  final avecProduits = boutiques.where((b) => b.nombreProduits > 0).toList();
  final produits = await Future.wait([for (final b in avecProduits) depot.produits(b.id)]);
  return [
    for (final (i, boutique) in avecProduits.indexed)
      for (final produit in produits[i]) (boutique: boutique, produit: produit),
  ]..sort((a, b) => a.produit.prix.compareTo(b.produit.prix));
});

/// Fournisseur de paiement actif, demandé au serveur à chaque écran de
/// paiement. `null` en production (rien à afficher) ou si la question
/// échoue : le bandeau est une aide au test, jamais un blocage.
final etatPaiementsProvider = FutureProvider.autoDispose<EtatPaiements?>((ref) async {
  if (SupabaseConfig.estProduction) return null;
  try {
    return await ref.watch(marcheRepositoryProvider).etatPaiements();
  } catch (_) {
    return null;
  }
});

/// Achats du compte connecté, en direct.
final mesAchatsProvider = StreamProvider.autoDispose<List<Commande>>((ref) {
  final uid = ref.watch(authStateProvider.select((etat) => etat.value?.uid));
  if (uid == null) return const Stream.empty();
  return ref.watch(marcheRepositoryProvider).watchMesAchats(uid);
});

/// Un achat du compte connecté ; `null` s'il n'existe pas (ou plus).
final achatProvider = Provider.autoDispose.family<AsyncValue<Commande?>, String>((ref, commandeId) {
  return ref.watch(mesAchatsProvider).whenData(
        (achats) => achats.where((c) => c.id == commandeId).firstOrNull,
      );
});

/// Photo d'un produit, gardée en mémoire pour la session (une liste qui
/// défile ne la retélécharge pas).
final photoProduitProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, chemin) {
  ref.keepAlive();
  return ref.watch(marcheRepositoryProvider).photoProduit(chemin);
});

/// Commande d'un lien de paiement (page publique, sans compte).
final commandeLienProvider = FutureProvider.autoDispose.family<CommandeLien, String>((ref, jeton) {
  return ref.watch(marcheRepositoryProvider).commandeLien(jeton);
});

// ---------------------------------------------------------------- boutique

String? _boutiqueCourante(Ref ref) => ref.watch(
      sessionProvider.select((session) {
        final profil = session.value?.profil;
        return profil != null && profil.estBoutique ? profil.groupeId : null;
      }),
    );

final produitsBoutiqueProvider = StreamProvider.autoDispose<List<Produit>>((ref) {
  final boutiqueId = _boutiqueCourante(ref);
  if (boutiqueId == null) return Stream.value(const []);
  return ref.watch(marcheRepositoryProvider).watchProduitsBoutique(boutiqueId);
});

final commandesBoutiqueProvider = StreamProvider.autoDispose<List<Commande>>((ref) {
  final boutiqueId = _boutiqueCourante(ref);
  if (boutiqueId == null) return Stream.value(const []);
  return ref.watch(marcheRepositoryProvider).watchCommandesBoutique(boutiqueId);
});

final commandeBoutiqueProvider = Provider.autoDispose.family<AsyncValue<Commande?>, String>((ref, commandeId) {
  return ref.watch(commandesBoutiqueProvider).whenData(
        (commandes) => commandes.where((c) => c.id == commandeId).firstOrNull,
      );
});

final statistiquesBoutiqueProvider = Provider.autoDispose<AsyncValue<StatistiquesBoutique>>((ref) {
  return ref.watch(commandesBoutiqueProvider).whenData(
        (commandes) => StatistiquesBoutique.calculer(commandes, aujourdhui: DateTime.now()),
      );
});

final boutiquePublieeProvider = FutureProvider.autoDispose<bool>((ref) async {
  final boutiqueId = _boutiqueCourante(ref);
  if (boutiqueId == null) return false;
  return ref.watch(marcheRepositoryProvider).estPubliee(boutiqueId);
});

// ----------------------------------------------------------------- actions

/// Action en cours sur le marché (demande, paiement, validation...) : les
/// écrans le suivent pour désactiver leurs boutons pendant la requête.
final actionMarcheProvider = AsyncNotifierProvider<ActionMarcheController, void>(ActionMarcheController.new);

class ActionMarcheController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<T> executer<T>(Future<T> Function(MarcheRepository depot) action) async {
    state = const AsyncLoading();
    try {
      final resultat = await action(ref.read(marcheRepositoryProvider));
      state = const AsyncData(null);
      return resultat;
    } catch (erreur, pile) {
      state = AsyncError(erreur, pile);
      rethrow;
    }
  }
}
