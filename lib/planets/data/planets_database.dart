import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'planets_database.g.dart';

/// The table with every planet downloaded from NASA.
@DataClassName('PlanetRow')
class Planets extends Table {
  TextColumn get name => text()();
  TextColumn get hostStar => text()();
  RealColumn get distanceInLightYears => real().nullable()();
  RealColumn get radiusInEarths => real().nullable()();
  RealColumn get starlightInEarths => real().nullable()();
  RealColumn get starTemperatureInKelvin => real().nullable()();
  RealColumn get temperatureInKelvin => real().nullable()();

  /// The planets stored by the first version of the app start as not disputed.
  BoolColumn get isDisputed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {name};
}

/// The database on the device, which screens read even without a connection.
@DriftDatabase(tables: [Planets])
class PlanetsDatabase extends _$PlanetsDatabase {
  new([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'planets'));

  @override
  int get schemaVersion => 3;

  /// Adds the columns for the labels, empty until the next download, so the
  /// user keeps the planets. Version 2 was never published.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      await migrator.addColumn(planets, planets.radiusInEarths);
      await migrator.addColumn(planets, planets.starlightInEarths);
      await migrator.addColumn(planets, planets.starTemperatureInKelvin);
      await migrator.addColumn(planets, planets.temperatureInKelvin);
      await migrator.addColumn(planets, planets.isDisputed);
    },
  );
}
