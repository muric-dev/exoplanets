import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'planets_database.g.dart';

/// The table with every planet downloaded from NASA.
@DataClassName('PlanetRow')
class Planets extends Table {
  TextColumn get name => text()();
  TextColumn get hostStar => text()();
  RealColumn get distanceInLightYears => real().nullable()();

  @override
  Set<Column> get primaryKey => {name};
}

/// The database on the device, which screens read even without a connection.
@DriftDatabase(tables: [Planets])
class PlanetsDatabase extends _$PlanetsDatabase {
  new([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'planets'));

  @override
  int get schemaVersion => 1;
}
