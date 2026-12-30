import 'dart:ui';

import 'package:exoplanets/app/app.dart';
import 'package:exoplanets/planets/data/planets_repository.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:exoplanets/planets/providers/planets_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol_finders/patrol_finders.dart';

import '../helpers/helpers.dart';

class PlanetsRobot {
  const new(this.$);

  final PatrolTester $;

  Future<void> openApp({
    required Locale locale,
    PlanetsRepository? repository,
  }) async {
    $.tester.platformDispatcher.localesTestValue = [locale];
    addTearDown($.tester.platformDispatcher.clearLocalesTestValue);
    await $.pumpWidgetAndSettle(
      ProviderScope(
        overrides: [
          planetsRepositoryProvider.overrideWithValue(
            repository ?? FakePlanetsRepository(),
          ),
        ],
        child: const App(),
      ),
    );
  }

  Future<void> scrollToPlanet(String name) async {
    // The defaults give up before the end of a list with several pages.
    await $(PlanetTileKey(name))
        .scrollTo(view: $(PlanetsKeys.list), step: 300, maxScrolls: 100);
  }

  Future<void> retry() => $(PlanetsKeys.retryButton).tap();

  void expectTitle(String title) {
    expect($(PlanetsKeys.title).text, title);
  }

  void expectPlanet(
    String name, {
    required String hostStar,
    required String distance,
  }) {
    final tile = $(PlanetTileKey(name));
    expect(tile.$(name), findsOneWidget);
    expect(tile.$(hostStar), findsOneWidget);
    expect(tile.$(distance), findsOneWidget);
  }

  void expectDownloadError(String message) {
    expect($(PlanetsKeys.error).text, message);
    expect($(PlanetsKeys.list), findsNothing);
  }

  void expectNoDownloadError() {
    expect($(PlanetsKeys.error), findsNothing);
  }
}
