import 'package:exoplanets/app/app_theme.dart';
import 'package:exoplanets/l10n/l10n.dart';
import 'package:exoplanets/planets/views/planets_screen.dart';
import 'package:material_ui/material_ui.dart';

/// The root of the app: its theme, languages and first screen.
class App extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light.data,
      darkTheme: AppTheme.dark.data,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const PlanetsScreen(),
    );
  }
}
