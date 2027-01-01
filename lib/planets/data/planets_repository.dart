import 'dart:developer';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:exoplanets/planets/constants.dart';
import 'package:exoplanets/planets/data/archive_planet.dart';
import 'package:exoplanets/planets/data/planets_database.dart';
import 'package:exoplanets/planets/models/planet.dart';

/// Downloads the planets from NASA once and reads them from the device.
class PlanetsRepository {
  new({required this._database, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: PlanetsConstants.connectTimeout,
              receiveTimeout: PlanetsConstants.receiveTimeout,
            ),
          );

  final PlanetsDatabase _database;
  final Dio _dio;

  /// Downloads the whole catalogue, unless it is already stored. Planets
  /// without any radius come from the first version of the app: they are
  /// replaced, or kept when the download fails.
  Future<void> downloadOnce() async {
    final planets = _database.planets;
    final withRadius = await planets
        .count(where: (planet) => planet.radiusInEarths.isNotNull())
        .getSingle();
    if (withRadius > 0) return;

    try {
      final rows = await _download();
      await _database.batch(
        (batch) => batch
          ..deleteAll(planets)
          ..insertAll(planets, rows),
      );
    } on Object catch (error, stackTrace) {
      final stored = await planets.count().getSingle();
      if (stored == 0) rethrow;
      log('Updating planets failed', error: error, stackTrace: stackTrace);
    }
  }

  /// Reads stored planets, nearest first and those without a distance last.
  Future<List<Planet>> fetchPage({
    required int offset,
    required int limit,
  }) async {
    final query = _database.select(_database.planets)
      ..orderBy([
        (planet) => OrderingTerm.asc(
          planet.distanceInLightYears,
          nulls: NullsOrder.last,
        ),
        // Planets of the same system share a distance.
        (planet) => OrderingTerm.asc(planet.name),
      ])
      ..limit(limit, offset: offset);

    return [
      for (final row in await query.get())
        Planet(
          name: row.name,
          hostStar: row.hostStar,
          distanceInLightYears: row.distanceInLightYears,
          radiusInEarths: row.radiusInEarths,
          starlightInEarths: row.starlightInEarths,
          starTemperatureInKelvin: row.starTemperatureInKelvin,
          temperatureInKelvin: row.temperatureInKelvin,
          isDisputed: row.isDisputed,
        ),
    ];
  }

  /// Requests and parses the catalogue in another isolate.
  Future<List<PlanetRow>> _download() {
    // The isolate can't receive `this`, because it holds the open database.
    final dio = _dio;
    return Isolate.run(() async {
      final response = await dio.get<List<dynamic>>(
        PlanetsConstants.archiveUrl,
        queryParameters: {
          'query': 'select ${ArchivePlanet.columns} from pscomppars',
          'format': 'json',
        },
      );
      return [
        for (final json in response.data!)
          ArchivePlanet.fromJson(json as Map<String, dynamic>).toRow(),
      ];
    });
  }
}
