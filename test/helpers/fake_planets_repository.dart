import 'package:exoplanets/planets/data/planets_repository.dart';
import 'package:exoplanets/planets/models/planet.dart';

/// Serves [planets] as if they were stored, after a download that fails while
/// [isOffline] is true.
class FakePlanetsRepository implements PlanetsRepository {
  new({this.planets = const [], this.isOffline = false});

  final List<Planet> planets;
  bool isOffline;

  /// The offsets of the pages that were read, in order.
  final List<int> readOffsets = [];

  @override
  Future<void> downloadOnce() async {
    if (isOffline) throw Exception('ORA-00904: invalid identifier');
  }

  @override
  Future<List<Planet>> fetchPage({
    required int offset,
    required int limit,
  }) async {
    readOffsets.add(offset);
    return planets.skip(offset).take(limit).toList();
  }
}
