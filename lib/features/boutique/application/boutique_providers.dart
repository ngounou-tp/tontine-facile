import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/boutique_repository.dart';
import '../../../data/repositories/supabase_boutique_repository.dart';
import '../../../domain/entities/boutique.dart';
import '../../auth/application/auth_providers.dart';

final boutiqueRepositoryProvider = Provider<BoutiqueRepository>((ref) {
  return SupabaseBoutiqueRepository(
    db: ref.watch(supabaseClientProvider).rest,
    changes: ref.watch(tableChangesProvider),
  );
});

/// Boutique du groupe affiché, en direct. `null` si le groupe affiché n'est
/// pas une boutique ; reste en chargement tant que la session n'est pas
/// connue.
final currentBoutiqueProvider = StreamProvider<Boutique?>((ref) {
  // Ne se réabonne que si le groupe affiché change, pas à chaque mise à
  // jour de la session (rôle modifié, autre groupe rejoint...).
  final cible = ref.watch(
    sessionProvider.select((session) {
      final profil = session.value?.profil;
      return (chargee: session.hasValue, groupeId: profil != null && profil.estBoutique ? profil.groupeId : null);
    }),
  );
  if (!cible.chargee) return const Stream.empty();
  final groupeId = cible.groupeId;
  if (groupeId == null) return Stream.value(null);
  return ref.watch(boutiqueRepositoryProvider).watchBoutique(groupeId);
});

/// Ouverture d'une boutique : l'écran suit son état pour désactiver son
/// bouton pendant la requête.
final creationBoutiqueControllerProvider = AsyncNotifierProvider<CreationBoutiqueController, void>(
  CreationBoutiqueController.new,
);

class CreationBoutiqueController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Renvoie l'identifiant du groupe créé.
  Future<String> creer({required String nomCompletProprietaire, required Boutique boutiqueSansId}) => _executer(
    state: (valeur) => state = valeur,
    action: () => ref
        .read(inscriptionServiceProvider)
        .creerBoutique(nomCompletProprietaire: nomCompletProprietaire, boutiqueSansId: boutiqueSansId),
  );
}

/// Définition du compte de versement par le propriétaire.
final versementControllerProvider = AsyncNotifierProvider<VersementController, void>(VersementController.new);

class VersementController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> definir(String groupeId, CompteVersement compte) => _executer(
    state: (valeur) => state = valeur,
    action: () => ref.read(boutiqueRepositoryProvider).definirVersement(groupeId, compte),
  );
}

Future<T> _executer<T>({required void Function(AsyncValue<void>) state, required Future<T> Function() action}) async {
  state(const AsyncLoading());
  try {
    final resultat = await action();
    state(const AsyncData(null));
    return resultat;
  } catch (error, stackTrace) {
    state(AsyncError(error, stackTrace));
    rethrow;
  }
}
