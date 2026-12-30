import 'dart:async';

import 'package:exoplanets/planets/keys.dart';
import 'package:exoplanets/planets/providers/planets_provider.dart';
import 'package:exoplanets/planets/widgets/planet_tile.dart';
import 'package:exoplanets/planets/widgets/planets_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the planets loaded so far, asking for more near the end, or the
/// error of the first download.
class PlanetsList extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(planetsProvider)) {
      AsyncValue(value: (:final planets, :final hasMore)) =>
        NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) {
            final metrics = notification.metrics;
            if (metrics.extentAfter < metrics.viewportDimension) {
              unawaited(ref.read(planetsProvider.notifier).loadMore());
            }
            return false;
          },
          child: ListView.builder(
            key: PlanetsKeys.list,
            itemCount: planets.length + (hasMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == planets.length) {
                return const ListTile(
                  title: Center(child: CircularProgressIndicator()),
                );
              }
              final planet = planets[index];
              return PlanetTile(
                key: PlanetTileKey(planet.name),
                planet: planet,
              );
            },
          ),
        ),
      AsyncValue(isLoading: true) => const Center(
        child: CircularProgressIndicator(),
      ),
      _ => PlanetsError(
        onRetry: () => ref.read(planetsProvider.notifier).retry(),
      ),
    };
  }
}
