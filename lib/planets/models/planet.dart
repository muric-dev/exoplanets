/// A planet as the app shows it, without details of NASA or Drift.
class Planet {
  const new({
    required this.name,
    required this.hostStar,
    required this.distanceInLightYears,
  });

  final String name;
  final String hostStar;

  /// Null when NASA has no distance for the planet's system.
  final double? distanceInLightYears;
}
