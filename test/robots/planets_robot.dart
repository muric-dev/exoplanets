import 'dart:ui';

import 'package:exoplanets/app/app.dart';
import 'package:exoplanets/planets/data/planets_repository.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:exoplanets/planets/providers/planets_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Text;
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
        .scrollTo(view: $(PlanetsKeys.scrollView), step: 300, maxScrolls: 100);
  }

  Future<void> retry() => $(PlanetsKeys.retryButton).tap();

  void expectTitle(String title) {
    expect($(PlanetsKeys.title).text, title);
  }

  void expectSubtitle(String subtitle) {
    expect($(PlanetsKeys.subtitle).text, subtitle);
  }

  void expectPlanet(String name, {required String distance}) {
    final tile = $(PlanetTileKey(name));
    expect(tile.$(name), findsOneWidget);
    // The number and its unit are two texts.
    final distanceTexts = $.tester
        .widgetList<Text>(tile.$(PlanetsKeys.distance).$(Text))
        .map((text) => text.data);
    expect(distanceTexts.join(' '), distance);
  }

  void expectFacts(String name, String facts) {
    final label = $(PlanetTileKey(name)).$(PlanetsKeys.facts);
    expect(label.text, facts);
  }

  void expectNoFacts(String name) {
    final label = $(PlanetTileKey(name)).$(PlanetsKeys.facts);
    expect(label, findsNothing);
  }

  void expectHabitable(String name, String text) {
    final label = $(PlanetTileKey(name)).$(PlanetsKeys.habitableLabel);
    expect(label.text, text);
  }

  void expectNotHabitable(String name) {
    final label = $(PlanetTileKey(name)).$(PlanetsKeys.habitableLabel);
    expect(label, findsNothing);
  }

  void expectDownloadError(String message) {
    expect($(PlanetsKeys.error).text, message);
    expect($(PlanetsKeys.list), findsNothing);
  }

  void expectNoDownloadError() {
    expect($(PlanetsKeys.error), findsNothing);
  }
}
