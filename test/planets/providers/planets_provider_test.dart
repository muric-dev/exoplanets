import 'package:exoplanets/planets/constants.dart';
import 'package:exoplanets/planets/models/planet.dart';
import 'package:exoplanets/planets/providers/planets_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/helpers.dart';

void main() {
  group(PlanetsNotifier, () {
    const pageSize = PlanetsConstants.pageSize;
    final planets = [
      for (var i = 0; i < pageSize + 5; i++)
        Planet(
          name: 'Planet $i',
          hostStar: 'Star $i',
          distanceInLightYears: i.toDouble(),
        ),
    ];

    ProviderContainer containerWith(FakePlanetsRepository repository) {
      return ProviderContainer.test(
        overrides: [planetsRepositoryProvider.overrideWithValue(repository)],
      );
    }

    test('loads the first page and adds the next one', () async {
      final container = containerWith(FakePlanetsRepository(planets: planets));

      final first = await container.read(planetsProvider.future);
      expect(first.planets, planets.take(pageSize));
      expect(first.hasMore, isTrue);

      await container.read(planetsProvider.notifier).loadMore();

      final all = container.read(planetsProvider).requireValue;
      expect(all.planets, planets);
      expect(all.hasMore, isFalse);
    });

    test('reads each page once when scrolling asks for it twice', () async {
      final repository = FakePlanetsRepository(planets: planets);
      final container = containerWith(repository);
      await container.read(planetsProvider.future);
      final notifier = container.read(planetsProvider.notifier);

      await Future.wait([notifier.loadMore(), notifier.loadMore()]);

      expect(repository.readOffsets, [0, pageSize]);
      expect(
        container.read(planetsProvider).requireValue.planets,
        hasLength(planets.length),
      );
    });

    test('shows the planets when a retry follows a failed download', () async {
      final repository = FakePlanetsRepository(
        planets: planets,
        isOffline: true,
      );
      final container = containerWith(repository);

      await expectLater(
        container.read(planetsProvider.future),
        throwsException,
      );

      repository.isOffline = false;
      container.read(planetsProvider.notifier).retry();

      final state = await container.read(planetsProvider.future);
      expect(state.planets, planets.take(pageSize));
    });
  });
}
