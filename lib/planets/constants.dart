import 'package:flutter/painting.dart';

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

  /// The height of the title before the user scrolls, below the status bar.
  static const titleHeight = 104.0;

  /// How much bigger the title is before the user scrolls.
  static const titleScale = 2.0;

  /// How much the phone's text size can enlarge the title, which is already
  /// big. Any more, and it would not fit in one line.
  static const maxTitleTextScale = 1.34;

  /// Lines up the title and the subtitle with the rows.
  static const titlePadding = EdgeInsets.fromLTRB(16, 0, 16, 12);
  static const subtitlePadding = EdgeInsets.fromLTRB(16, 0, 16, 12);

  /// The least height of a planet's row. It grows with the user's text size.
  static const tileHeight = 72.0;

  /// The space between the columns of a row.
  static const columnGap = 12.0;

  /// NASA gives temperatures in kelvin, and the app shows degrees Celsius.
  static const zeroCelsiusInKelvin = 273.15;

  /// The largest radius of each category, in Earth radii, from
  /// Kopparapu et al. 2018 (https://arxiv.org/abs/1802.09602).
  static const maxRockyRadius = 1.0;
  static const maxSuperEarthRadius = 1.75;
  static const maxSubNeptuneRadius = 3.5;
  static const maxSubJovianRadius = 6.0;

  /// The radii, in Earth radii, of a planet that is probably rocky and can
  /// hold water: above the minimum and up to the maximum. They are those of the
  /// conservative sample of the Habitable Worlds Catalog
  /// (https://phl.upr.edu/hwc).
  static const minHabitableRadius = 0.5;
  static const maxHabitableRadius = 1.6;

  /// The most and the least starlight, where Earth gets 1, that allow liquid
  /// water: the "recent Venus" and "early Mars" limits of Kopparapu et al. 2014
  /// (https://arxiv.org/abs/1404.5292, table 1). Each is a polynomial of the
  /// star's temperature minus [sunTemperature], from the constant term up.
  static const maxStarlightCoefficients = [
    1.776,
    2.136e-4,
    2.533e-8,
    -1.332e-11,
    -3.097e-15,
  ];
  static const minStarlightCoefficients = [
    0.32,
    5.547e-5,
    1.526e-9,
    -2.874e-12,
    -5.011e-16,
  ];

  /// The Sun's temperature in kelvin, as those polynomials use it.
  static const sunTemperature = 5780.0;

  /// The star temperatures, in kelvin, that those polynomials cover.
  static const minStarTemperature = 2600.0;
  static const maxStarTemperature = 7200.0;
}
