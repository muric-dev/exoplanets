import 'package:flutter/foundation.dart';

/// The keys that tests use to find the widgets of the planets screen.
abstract final class PlanetsKeys {
  static const title = Key('planets_title');
  static const subtitle = Key('planets_subtitle');
  static const scrollView = Key('planets_scroll_view');
  static const list = Key('planets_list');
  static const error = Key('planets_error');
  static const retryButton = Key('planets_retry_button');

  /// Each tile of the list has its own.
  static const distance = Key('planet_distance');
  static const facts = Key('planet_facts');
  static const habitableLabel = Key('planet_habitable_label');
}

/// The key of the tile that shows the planet with this name.
class PlanetTileKey extends ValueKey<String> {
  const new(super.value);
}
