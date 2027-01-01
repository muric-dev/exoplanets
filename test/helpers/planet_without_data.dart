import 'package:exoplanets/planets/models/planet.dart';

/// A planet of which NASA knows, at most, the distance.
Planet planetWithoutData(String name, {double? distanceInLightYears}) {
  return Planet(
    name: name,
    hostStar: 'Star of $name',
    distanceInLightYears: distanceInLightYears,
    radiusInEarths: null,
    starlightInEarths: null,
    starTemperatureInKelvin: null,
    temperatureInKelvin: null,
    isDisputed: false,
  );
}
