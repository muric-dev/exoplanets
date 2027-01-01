import 'dart:ui';

import 'package:exoplanets/planets/models/planet.dart';
import 'package:patrol_finders/patrol_finders.dart';

import '../../helpers/helpers.dart';
import '../../robots/planets_robot.dart';

void main() {
  const proxima = Planet(
    name: 'Proxima Cen b',
    hostStar: 'Proxima Cen',
    distanceInLightYears: 4.2439,
  );

  patrolWidgetTest('shows more planets as the user scrolls, down to those '
      'without a distance', ($) async {
    final planets = PlanetsRobot($);

    await planets.openApp(
      locale: const Locale('en'),
      repository: FakePlanetsRepository(
        planets: [
          proxima,
          for (var i = 0; i < 70; i++)
            Planet(
              name: 'Planet $i',
              hostStar: 'Star $i',
              distanceInLightYears: 5.0 + i,
            ),
          const Planet(
            name: 'Mystery b',
            hostStar: 'Mystery',
            distanceInLightYears: null,
          ),
        ],
      ),
    );
    planets.expectPlanet('Proxima Cen b', distance: '4.2 light years');

    await planets.scrollToPlanet('Mystery b');

    planets.expectPlanet('Mystery b', distance: 'Unknown');
  });

  patrolWidgetTest('tells how the planets are ordered and where the data come '
      'from', ($) async {
    final planets = PlanetsRobot($);

    await planets.openApp(
      locale: const Locale('es'),
      repository: FakePlanetsRepository(planets: const [proxima]),
    );

    planets.expectSubtitle('Los más cercanos, según la NASA');
  });

  patrolWidgetTest('explains a failed download and shows the planets after '
      'retrying', ($) async {
    final planets = PlanetsRobot($);
    final repository = FakePlanetsRepository(
      planets: const [proxima],
      isOffline: true,
    );

    await planets.openApp(locale: const Locale('es'), repository: repository);
    planets.expectDownloadError(
      'No pudimos descargar los planetas. Revisa tu conexión e inténtalo de '
      'nuevo.',
    );

    repository.isOffline = false;
    await planets.retry();

    planets
      ..expectNoDownloadError()
      ..expectPlanet('Proxima Cen b', distance: '4,2 años luz');
  });
}
