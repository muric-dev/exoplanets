import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:exoplanets/planets/data/planets_database.dart';
import 'package:exoplanets/planets/data/planets_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group(PlanetsRepository, () {
    late PlanetsDatabase database;

    setUp(() => database = PlanetsDatabase(NativeDatabase.memory()));
    tearDown(() => database.close());

    PlanetsRepository repositoryWith(_FakeArchive archive) {
      return PlanetsRepository(
        database: database,
        dio: Dio()..httpClientAdapter = archive,
      );
    }

    test('stores the download nearest first and unknown distances last, '
        'and reads it by pages', () async {
      final repository = repositoryWith(const _FakeArchive(_catalogue));

      await repository.downloadOnce();
      final firstPage = await repository.fetchPage(offset: 0, limit: 2);
      final secondPage = await repository.fetchPage(offset: 2, limit: 2);

      expect(firstPage.map((planet) => planet.name), [
        'Proxima Cen b',
        'Proxima Cen d',
      ]);
      expect(firstPage.first.hostStar, 'Proxima Cen');
      expect(firstPage.first.distanceInLightYears, closeTo(4.24, 0.01));
      expect(secondPage.map((planet) => planet.name), [
        'Barnard b',
        'Mystery b',
      ]);
      expect(secondPage.last.distanceInLightYears, isNull);
    });

    test('stores what it takes to tell whether a planet may be '
        'habitable', () async {
      final repository = repositoryWith(const _FakeArchive(_catalogue));

      await repository.downloadOnce();
      final planets = await repository.fetchPage(offset: 0, limit: 4);

      expect(planets.first.radiusInEarths, 1.02);
      expect(planets.first.starlightInEarths, 0.641);
      expect(planets.first.starTemperatureInKelvin, 2900);
      expect(planets.first.temperatureInKelvin, 218);
      expect(planets.first.isDisputed, isFalse);
      expect(planets.last.isDisputed, isTrue);
      expect(planets.last.radiusInEarths, isNull);
    });

    test('downloads the planets again after updating from the version '
        'without labels', () async {
      await database.close();
      database = PlanetsDatabase(
        NativeDatabase.memory(setup: (raw) => raw.execute(_firstVersion)),
      );
      final repository = repositoryWith(const _FakeArchive(_catalogue));

      await repository.downloadOnce();

      final planets = await repository.fetchPage(offset: 0, limit: 10);
      expect(planets, hasLength(4));
      expect(planets.first.radiusInEarths, 1.02);
    });

    test('keeps the old planets when updating without a connection, and '
        'downloads them at the next start', () async {
      await database.close();
      database = PlanetsDatabase(
        NativeDatabase.memory(setup: (raw) => raw.execute(_firstVersion)),
      );
      final offline = repositoryWith(const _FakeArchive.offline());
      final online = repositoryWith(const _FakeArchive(_catalogue));

      await offline.downloadOnce();
      final oldPlanets = await offline.fetchPage(offset: 0, limit: 10);
      await online.downloadOnce();
      final newPlanets = await online.fetchPage(offset: 0, limit: 10);

      expect(oldPlanets.single.name, 'Old b');
      expect(oldPlanets.single.isPotentiallyHabitable, isFalse);
      expect(newPlanets, hasLength(4));
    });

    test('keeps the stored planets without using the network again', () async {
      await repositoryWith(const _FakeArchive(_catalogue)).downloadOnce();
      final offline = repositoryWith(const _FakeArchive.offline());

      await offline.downloadOnce();

      expect(await offline.fetchPage(offset: 0, limit: 10), hasLength(4));
    });

    test('stores nothing when NASA answers with an error', () async {
      final repository = repositoryWith(const _FakeArchive.error());

      await expectLater(repository.downloadOnce(), throwsA(anything));

      expect(await repository.fetchPage(offset: 0, limit: 10), isEmpty);
    });
  });
}

const _catalogue = '''
[
{"pl_name": "Mystery b", "hostname": "Mystery", "sy_dist": null, "pl_rade": null, "pl_insol": null, "st_teff": null, "pl_eqt": null, "pl_controv_flag": 1},
{"pl_name": "Barnard b", "hostname": "Barnard's star", "sy_dist": 1.82655000},
{"pl_name": "Proxima Cen d", "hostname": "Proxima Cen", "sy_dist": 1.30119000},
{"pl_name": "Proxima Cen b", "hostname": "Proxima Cen", "sy_dist": 1.30119000, "pl_rade": 1.02, "pl_insol": 0.641, "st_teff": 2900, "pl_eqt": 218, "pl_controv_flag": 0}
]
''';

/// The database as the first version of the app left it, with one planet.
const _firstVersion = '''
CREATE TABLE planets (
  name TEXT NOT NULL PRIMARY KEY,
  host_star TEXT NOT NULL,
  distance_in_light_years REAL
);
INSERT INTO planets VALUES ('Old b', 'Old', 1.0);
PRAGMA user_version = 1;
''';

const _archiveError = '''
<VOTABLE><RESOURCE type="results">
<INFO name="QUERY_STATUS" value="ERROR">ORA-00904: invalid identifier</INFO>
</RESOURCE></VOTABLE>
''';

/// Answers like NASA's archive, which sends its errors as XML.
class _FakeArchive implements HttpClientAdapter {
  const new(this.body)
    : statusCode = 200,
      contentType = 'application/json',
      isOffline = false;

  const new error()
    : body = _archiveError,
      statusCode = 400,
      contentType = 'application/xml',
      isOffline = false;

  const new offline()
    : body = '',
      statusCode = 0,
      contentType = '',
      isOffline = true;

  final String body;
  final int statusCode;
  final String contentType;
  final bool isOffline;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (isOffline) throw Exception('No connection');
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [contentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
