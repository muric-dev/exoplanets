import 'package:exoplanets/planets/models/planet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// The Earth, unless a test changes something.
  Planet planetWith({
    double? radius = 1,
    double? starlight = 1,
    double? starTemperature = 5780,
    bool isDisputed = false,
  }) {
    return Planet(
      name: 'Planet b',
      hostStar: 'Star',
      distanceInLightYears: 10,
      radiusInEarths: radius,
      starlightInEarths: starlight,
      starTemperatureInKelvin: starTemperature,
      temperatureInKelvin: null,
      isDisputed: isDisputed,
    );
  }

  group(PlanetCategory, () {
    for (final (radius, category) in [
      (1.0, PlanetCategory.rocky),
      (1.01, PlanetCategory.superEarth),
      (1.75, PlanetCategory.superEarth),
      (1.76, PlanetCategory.subNeptune),
      (3.5, PlanetCategory.subNeptune),
      (3.51, PlanetCategory.subJovian),
      (6.0, PlanetCategory.subJovian),
      (6.01, PlanetCategory.jovian),
    ]) {
      test('of a planet with $radius Earth radii is ${category.name}', () {
        expect(planetWith(radius: radius).category, category);
      });
    }

    test('is unknown without a radius', () {
      expect(planetWith(radius: null).category, isNull);
    });
  });

  // The cases follow the order of the questions in
  // docs/domain/categories-and-habitability.md. Each planet that fails does it
  // for one reason only, with NASA's data of 2027-01-01.
  group('A planet may be habitable', () {
    for (final (name, planet) in [
      ('the Earth', planetWith()),
      ('Mars', planetWith(radius: 0.532, starlight: 0.431)),
      (
        'Kepler-1652 b, of the largest size allowed',
        planetWith(radius: 1.6, starlight: 0.81, starTemperature: 3638),
      ),
      (
        'TRAPPIST-1 e, whose star is colder than those of the model',
        planetWith(radius: 0.92, starlight: 0.646, starTemperature: 2566),
      ),
      (
        'one around a much colder star, with the limits of 2600 K',
        planetWith(starlight: 1.44, starTemperature: 2000),
      ),
    ]) {
      test('like $name', () {
        expect(planet.isPotentiallyHabitable, isTrue);
      });
    }

    test('around a star like the Sun, but not with the same starlight around '
        'a red dwarf', () {
      final aroundSun = planetWith(starlight: 1.6);
      final aroundRedDwarf = planetWith(starlight: 1.6, starTemperature: 3000);

      expect(aroundSun.isPotentiallyHabitable, isTrue);
      expect(aroundRedDwarf.isPotentiallyHabitable, isFalse);
    });
  });

  group('A planet is not called habitable', () {
    for (final (reason, planet) in [
      (
        'when a study doubts that it exists, like Kepler-186 f',
        planetWith(
          radius: 1.17,
          starlight: 0.3,
          starTemperature: 3755,
          isDisputed: true,
        ),
      ),
      ('without a radius', planetWith(radius: null)),
      ('without its starlight', planetWith(starlight: null)),
      (
        'without the temperature of its star',
        planetWith(starTemperature: null),
      ),
      ('when it is too small to keep an atmosphere', planetWith(radius: 0.5)),
      (
        'when it is too big to be rocky, like LHS 1140 b',
        planetWith(radius: 1.73, starlight: 0.43, starTemperature: 3096),
      ),
      (
        'when its star is hotter than those of the model',
        planetWith(starTemperature: 7201),
      ),
      (
        'with too much starlight, like Venus',
        planetWith(radius: 0.95, starlight: 1.911),
      ),
      (
        'with too little starlight, like TRAPPIST-1 h',
        planetWith(radius: 0.755, starlight: 0.144, starTemperature: 2566),
      ),
    ]) {
      test(reason, () {
        expect(planet.isPotentiallyHabitable, isFalse);
      });
    }
  });
}
