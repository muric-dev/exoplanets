import 'package:exoplanets/l10n/l10n.dart';
import 'package:exoplanets/planets/models/planet.dart';
import 'package:material_ui/material_ui.dart';

/// One planet of the list: its name, star and distance.
class PlanetTile extends StatelessWidget {
  const new({required this.planet, super.key});

  final Planet planet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final distance = planet.distanceInLightYears;
    final effectiveDistance = distance == null
        ? l10n.planetDistanceUnknown
        : l10n.planetDistance(distance);

    return ListTile(
      title: Text(planet.name),
      subtitle: Text(planet.hostStar),
      trailing: Text(effectiveDistance),
    );
  }
}
