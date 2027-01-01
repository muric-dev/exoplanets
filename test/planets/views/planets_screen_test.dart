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
    radiusInEarths: 1.02,
    starlightInEarths: 0.641,
    starTemperatureInKelvin: 2900,
    temperatureInKelvin: 218,
    isDisputed: false,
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
            planetWithoutData('Planet $i', distanceInLightYears: 5.0 + i),
          planetWithoutData('Mystery b'),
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

  patrolWidgetTest('tells what each planet is like and whether it may be '
      'habitable, and nothing without data', ($) async {
    final planets = PlanetsRobot($);

    await planets.openApp(
      locale: const Locale('es'),
      repository: FakePlanetsRepository(
        planets: [
          proxima,
          const Planet(
            name: 'Hot Jupiter b',
            hostStar: 'Hot Jupiter',
            distanceInLightYears: 50,
            radiusInEarths: 12,
            starlightInEarths: 900,
            starTemperatureInKelvin: 5800,
            temperatureInKelvin: 1400,
            isDisputed: false,
          ),
          planetWithoutData('Mystery b'),
        ],
      ),
    );

    planets
      ..expectFacts('Proxima Cen b', 'Supertierra · ≈ -55 °C')
      ..expectHabitable('Proxima Cen b', 'Posiblemente habitable')
      ..expectFacts('Hot Jupiter b', 'Joviano · ≈ 1.127 °C')
      ..expectNotHabitable('Hot Jupiter b')
      ..expectNoFacts('Mystery b')
      ..expectNotHabitable('Mystery b');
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
