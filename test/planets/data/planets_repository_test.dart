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
{"pl_name": "Mystery b", "hostname": "Mystery", "sy_dist": null},
{"pl_name": "Barnard b", "hostname": "Barnard's star", "sy_dist": 1.82655000},
{"pl_name": "Proxima Cen d", "hostname": "Proxima Cen", "sy_dist": 1.30119000},
{"pl_name": "Proxima Cen b", "hostname": "Proxima Cen", "sy_dist": 1.30119000}
]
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
