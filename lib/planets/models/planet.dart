import 'dart:math';

import 'package:exoplanets/planets/constants.dart';

/// Groups planets by radius only, so it says nothing about their real
/// composition.
enum PlanetCategory { rocky, superEarth, subNeptune, subJovian, jovian }

/// A planet as the app shows it, without details of NASA or Drift.
class Planet {
  const new({
    required this.name,
    required this.hostStar,
    required this.distanceInLightYears,
    required this.radiusInEarths,
    required this.starlightInEarths,
    required this.starTemperatureInKelvin,
    required this.temperatureInKelvin,
    required this.isDisputed,
  });

  final String name;
  final String hostStar;

  /// Null when NASA has no distance for the planet's system.
  final double? distanceInLightYears;

  /// Null when NASA has no radius, as with the next two values.
  final double? radiusInEarths;

  /// The light that reaches the planet from its star, where Earth gets 1.
  final double? starlightInEarths;
  final double? starTemperatureInKelvin;

  /// An estimate that leaves out the atmosphere, so the surface may be much
  /// warmer. Null when NASA has none.
  final double? temperatureInKelvin;

  /// Whether some study doubts that the planet exists.
  final bool isDisputed;

  /// The estimated temperature as people read it, without decimals.
  int? get temperatureInCelsius {
    final kelvin = temperatureInKelvin;
    if (kelvin == null) return null;
    return (kelvin - PlanetsConstants.zeroCelsiusInKelvin).round();
  }

  /// Null when the radius is unknown.
  PlanetCategory? get category => switch (radiusInEarths) {
    null => null,
    <= PlanetsConstants.maxRockyRadius => PlanetCategory.rocky,
    <= PlanetsConstants.maxSuperEarthRadius => PlanetCategory.superEarth,
    <= PlanetsConstants.maxSubNeptuneRadius => PlanetCategory.subNeptune,
    <= PlanetsConstants.maxSubJovianRadius => PlanetCategory.subJovian,
    _ => PlanetCategory.jovian,
  };

  /// Whether its size and starlight allow liquid water on the surface. Nobody
  /// has confirmed water on any of these planets. Never true for a planet that
  /// may not exist.
  bool get isPotentiallyHabitable {
    if (isDisputed) return false;

    final radius = radiusInEarths;
    final starlight = starlightInEarths;
    final temperature = starTemperatureInKelvin;
    if (radius == null || starlight == null || temperature == null) {
      return false;
    }
    if (radius <= PlanetsConstants.minHabitableRadius ||
        radius > PlanetsConstants.maxHabitableRadius) {
      return false;
    }
    if (temperature > PlanetsConstants.maxStarTemperature) return false;

    // TRAPPIST-1 is slightly colder than the coldest star of the model.
    final modelTemperature = max(
      temperature,
      PlanetsConstants.minStarTemperature,
    );
    return starlight >=
            _starlightLimit(
              PlanetsConstants.minStarlightCoefficients,
              modelTemperature,
            ) &&
        starlight <=
            _starlightLimit(
              PlanetsConstants.maxStarlightCoefficients,
              modelTemperature,
            );
  }

  double _starlightLimit(List<double> coefficients, double temperature) {
    final difference = temperature - PlanetsConstants.sunTemperature;
    return coefficients.reversed.fold(
      0,
      (sum, coefficient) => sum * difference + coefficient,
    );
  }
}
