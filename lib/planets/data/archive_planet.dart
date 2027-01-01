import 'package:exoplanets/planets/constants.dart';
import 'package:exoplanets/planets/data/planets_database.dart';
import 'package:json_annotation/json_annotation.dart';

part 'archive_planet.g.dart';

/// A row of `pscomppars`, the NASA table with one row per planet.
@JsonSerializable(createToJson: false, createFieldMap: true)
class ArchivePlanet {
  const new({
    required this.name,
    required this.hostStar,
    required this.distanceInParsecs,
    required this.radiusInEarths,
    required this.starlightInEarths,
    required this.starTemperatureInKelvin,
    required this.temperatureInKelvin,
    required this.disputedFlag,
  });

  factory fromJson(Map<String, dynamic> json) => _$ArchivePlanetFromJson(json);

  /// The columns to ask NASA for. A column missing from the query would arrive
  /// as null, without an error, so they come from the JSON keys below.
  static final String columns = _$ArchivePlanetFieldMap.values.join(',');

  @JsonKey(name: 'pl_name')
  final String name;

  @JsonKey(name: 'hostname')
  final String hostStar;

  @JsonKey(name: 'sy_dist')
  final double? distanceInParsecs;

  /// NASA estimates it from the mass when nobody has measured it.
  @JsonKey(name: 'pl_rade')
  final double? radiusInEarths;

  @JsonKey(name: 'pl_insol')
  final double? starlightInEarths;

  @JsonKey(name: 'st_teff')
  final double? starTemperatureInKelvin;

  /// An estimate that leaves out the atmosphere.
  @JsonKey(name: 'pl_eqt')
  final double? temperatureInKelvin;

  /// 1 when some study doubts that the planet exists, and 0 otherwise.
  @JsonKey(name: 'pl_controv_flag', defaultValue: 0)
  final int disputedFlag;

  PlanetRow toRow() {
    final parsecs = distanceInParsecs;
    final effectiveLightYears = parsecs == null
        ? null
        : parsecs * PlanetsConstants.lightYearsPerParsec;

    return PlanetRow(
      name: name,
      hostStar: hostStar,
      distanceInLightYears: effectiveLightYears,
      radiusInEarths: radiusInEarths,
      starlightInEarths: starlightInEarths,
      starTemperatureInKelvin: starTemperatureInKelvin,
      temperatureInKelvin: temperatureInKelvin,
      isDisputed: disputedFlag == 1,
    );
  }
}
