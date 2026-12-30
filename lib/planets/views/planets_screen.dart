import 'package:exoplanets/l10n/l10n.dart';
import 'package:exoplanets/planets/keys.dart';
import 'package:material_ui/material_ui.dart';

class PlanetsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.planetsTitle, key: PlanetsKeys.title),
      ),
    );
  }
}
