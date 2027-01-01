import 'package:exoplanets/l10n/l10n.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:exoplanets/planets/models/planet.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the category and the estimated temperature in one line, and whether
/// the planet may be habitable below. It takes no space when NASA lacks the
/// data.
class PlanetLabels extends StatelessWidget {
  const new({required this.planet, super.key});

  final Planet planet;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final category = switch (planet.category) {
      null => null,
      PlanetCategory.rocky => l10n.planetCategoryRocky,
      PlanetCategory.superEarth => l10n.planetCategorySuperEarth,
      PlanetCategory.subNeptune => l10n.planetCategorySubNeptune,
      PlanetCategory.subJovian => l10n.planetCategorySubJovian,
      PlanetCategory.jovian => l10n.planetCategoryJovian,
    };
    final celsius = planet.temperatureInCelsius;
    final facts = [
      ?category,
      if (celsius != null) l10n.planetTemperature(celsius),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (facts.isNotEmpty)
          Text(
            facts.join(' · '),
            key: PlanetsKeys.facts,
            style: theme.textTheme.bodyMedium,
          ),
        if (planet.isPotentiallyHabitable)
          Text(
            l10n.planetPotentiallyHabitable,
            key: PlanetsKeys.habitableLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}
