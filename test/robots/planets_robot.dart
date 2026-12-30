import 'dart:ui';

import 'package:exoplanets/app/app.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol_finders/patrol_finders.dart';

class PlanetsRobot {
  const new(this.$);

  final PatrolTester $;

  Future<void> openApp({required Locale locale}) async {
    $.tester.platformDispatcher.localesTestValue = [locale];
    addTearDown($.tester.platformDispatcher.clearLocalesTestValue);
    await $.pumpWidgetAndSettle(const App());
  }

  void expectTitle(String title) {
    expect($(PlanetsKeys.title).text, title);
  }
}
