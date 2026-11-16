import 'package:exoplanets/app/app.dart';
import 'package:exoplanets/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
