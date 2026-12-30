/// The fixed numbers and addresses of the planets feature.
abstract final class PlanetsConstants {
  /// NASA's service for queries.
  static const archiveUrl =
      'https://exoplanetarchive.ipac.caltech.edu/TAP/sync';

  /// How long to wait for a connection to NASA.
  static const connectTimeout = Duration(seconds: 15);

  /// How long to wait for NASA's data. It usually takes about 2 seconds.
  static const receiveTimeout = Duration(seconds: 30);

  /// NASA gives distances in parsecs, and the app shows light years.
  static const lightYearsPerParsec = 3.26156;

  /// How many planets the list reads from Drift at a time.
  static const pageSize = 30;
}
