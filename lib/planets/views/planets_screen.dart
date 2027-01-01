import 'dart:async';

import 'package:exoplanets/l10n/l10n.dart';
import 'package:exoplanets/planets/constants.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:exoplanets/planets/providers/planets_provider.dart';
import 'package:exoplanets/planets/widgets/planets_list.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen: the planets closest to Earth, below a large title that
/// shrinks into the bar as the user scrolls. It asks for more planets near the
/// end.
class PlanetsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return Scaffold(
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          final metrics = notification.metrics;
          if (metrics.extentAfter < metrics.viewportDimension) {
            unawaited(ref.read(planetsProvider.notifier).loadMore());
          }
          return false;
        },
        child: CustomScrollView(
          key: PlanetsKeys.scrollView,
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: PlanetsConstants.titleHeight,
              flexibleSpace: FlexibleSpaceBar(
                title: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: PlanetsConstants.maxTitleTextScale,
                  child: Text(l10n.planetsTitle, key: PlanetsKeys.title),
                ),
                centerTitle: false,
                titlePadding: PlanetsConstants.titlePadding,
                expandedTitleScale: PlanetsConstants.titleScale,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: PlanetsConstants.subtitlePadding,
                child: Text(
                  l10n.planetsSubtitle,
                  key: PlanetsKeys.subtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
            const SliverSafeArea(top: false, sliver: PlanetsList()),
          ],
        ),
      ),
    );
  }
}
