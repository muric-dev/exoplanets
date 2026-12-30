import 'dart:ui';

import 'package:patrol_finders/patrol_finders.dart';

import '../../robots/planets_robot.dart';

void main() {
  patrolWidgetTest('opens on the planets screen in English', ($) async {
    final planets = PlanetsRobot($);

    await planets.openApp(locale: const Locale('en'));

    planets.expectTitle('Exoplanets');
  });

  patrolWidgetTest('opens on the planets screen in Spanish', ($) async {
    final planets = PlanetsRobot($);

    await planets.openApp(locale: const Locale('es'));

    planets.expectTitle('Exoplanetas');
  });
}
