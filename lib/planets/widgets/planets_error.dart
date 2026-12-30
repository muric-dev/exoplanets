import 'package:exoplanets/l10n/l10n.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the user that the download failed and lets them retry it.
class PlanetsError extends StatelessWidget {
  const new({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              l10n.planetsError,
              key: PlanetsKeys.error,
              textAlign: TextAlign.center,
            ),
          ),
          FilledButton(
            key: PlanetsKeys.retryButton,
            onPressed: onRetry,
            child: Text(l10n.planetsRetry),
          ),
        ],
      ),
    );
  }
}
