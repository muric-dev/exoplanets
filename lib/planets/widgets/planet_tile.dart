import 'package:exoplanets/l10n/l10n.dart';
import 'package:exoplanets/planets/constants.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:exoplanets/planets/models/planet.dart';
import 'package:exoplanets/planets/widgets/planet_labels.dart';
import 'package:material_ui/material_ui.dart';

/// One planet of the list. It leaves out the star, because almost every planet
/// has its star's name in its own.
class PlanetTile extends StatelessWidget {
  const new({required this.planet, super.key});

  final Planet planet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final texts = Theme.of(context).textTheme;
    final distance = planet.distanceInLightYears;

    return ListTile(
      minTileHeight: PlanetsConstants.tileHeight,
      title: Row(
        spacing: PlanetsConstants.columnGap,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(planet.name, style: texts.titleMedium),
                PlanetLabels(planet: planet),
              ],
            ),
          ),
          Column(
            key: PlanetsKeys.distance,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (distance == null)
                Text(l10n.planetDistanceUnknown, style: texts.bodySmall)
              else ...[
                Text(l10n.planetDistance(distance), style: texts.bodyLarge),
                Text(l10n.planetDistanceUnit, style: texts.bodySmall),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
