import 'dart:developer';

import 'package:exoplanets/planets/constants.dart';
import 'package:exoplanets/planets/data/planets_database.dart';
import 'package:exoplanets/planets/data/planets_repository.dart';
import 'package:exoplanets/planets/models/planet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The planets loaded so far, and whether there are more to load.
typedef PlanetsState = ({List<Planet> planets, bool hasMore});

/// The repository, with a database that closes when nobody uses it.
final planetsRepositoryProvider = Provider<PlanetsRepository>((ref) {
  final database = PlanetsDatabase();
  ref.onDispose(database.close);
  return PlanetsRepository(database: database);
});

/// Only the user retries a failed download, so Riverpod's own retry is off.
final planetsProvider = AsyncNotifierProvider<PlanetsNotifier, PlanetsState>(
  PlanetsNotifier.new,
  retry: (_, _) => null,
);

/// Loads the list of planets page by page.
class PlanetsNotifier extends AsyncNotifier<PlanetsState> {
  bool _isLoadingMore = false;

  @override
  Future<PlanetsState> build() async {
    final repository = ref.watch(planetsRepositoryProvider);
    try {
      await repository.downloadOnce();
      return await _loadPage(after: []);
    } on Object catch (error, stackTrace) {
      log('Loading planets failed', error: error, stackTrace: stackTrace);
      rethrow;
    }
  }

  void retry() => ref.invalidateSelf();

  /// Adds the next page. Scrolling calls it many times near the end of the
  /// list, so it ignores the calls that arrive while a page is loading.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _isLoadingMore) return;

    _isLoadingMore = true;
    try {
      state = AsyncData(await _loadPage(after: current.planets));
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<PlanetsState> _loadPage({required List<Planet> after}) async {
    final page = await ref
        .read(planetsRepositoryProvider)
        .fetchPage(offset: after.length, limit: PlanetsConstants.pageSize);
    return (
      planets: [...after, ...page],
      hasMore: page.length == PlanetsConstants.pageSize,
    );
  }
}
