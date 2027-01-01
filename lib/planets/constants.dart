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
}
