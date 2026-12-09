import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/caisse_tontine_repository.dart';
import '../../../data/repositories/supabase_caisse_tontine_repository.dart';
import '../../../domain/entities/caisse_tontine.dart';
import '../../auth/application/auth_providers.dart';

final caisseTontineRepositoryProvider = Provider<CaisseTontineRepository>((ref) {
  return SupabaseCaisseTontineRepository(
    client: ref.watch(supabaseClientProvider),
    changes: ref.watch(tableChangesProvider),
  );
});

String? _groupeTontine(Ref ref) => ref.watch(
      sessionProvider.select((session) {
        final profil = session.value?.profil;
        return profil != null && !profil.estBoutique ? profil.groupeId : null;
      }),
    );

/// Versements de la tontine courante, en direct.
final versementsTontineProvider = StreamProvider.autoDispose<List<VersementTontine>>((ref) {
  final groupeId = _groupeTontine(ref);
  if (groupeId == null) return Stream.value(const []);
  return ref.watch(caisseTontineRepositoryProvider).watchVersements(groupeId);
});

/// Cagnotte de chaque tour, rechargée quand un versement change.
final cagnottesProvider = FutureProvider.autoDispose<Map<String, CagnotteTour>>((ref) async {
  final groupeId = _groupeTontine(ref);
  if (groupeId == null) return const {};
  ref.watch(versementsTontineProvider);
  final liste = await ref.watch(caisseTontineRepositoryProvider).cagnottes(groupeId);
  return {for (final c in liste) c.tourId: c};
});

/// Numéro de versement du compte connecté dans la tontine courante.
final monNumeroVersementProvider = FutureProvider.autoDispose<NumeroVersement?>((ref) async {
  final groupeId = _groupeTontine(ref);
  final uid = ref.watch(authStateProvider.select((etat) => etat.value?.uid));
  if (groupeId == null || uid == null) return null;
  return ref.watch(caisseTontineRepositoryProvider).monNumero(groupeId, uid);
});

/// Action en cours sur la caisse (cotisation, versement…).
final actionCaisseProvider = AsyncNotifierProvider<ActionCaisseController, void>(ActionCaisseController.new);

class ActionCaisseController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<T> executer<T>(Future<T> Function(CaisseTontineRepository depot) action) async {
    state = const AsyncLoading();
    try {
      final resultat = await action(ref.read(caisseTontineRepositoryProvider));
      state = const AsyncData(null);
      return resultat;
    } catch (erreur, pile) {
      state = AsyncError(erreur, pile);
      rethrow;
    }
  }
}
