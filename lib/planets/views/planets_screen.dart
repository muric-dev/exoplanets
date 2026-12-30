import 'package:exoplanets/l10n/l10n.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:exoplanets/planets/widgets/planets_list.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen: a title above the planets closest to Earth.
class PlanetsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.planetsTitle, key: PlanetsKeys.title),
      ),
      body: const PlanetsList(),
    );
  }
}
