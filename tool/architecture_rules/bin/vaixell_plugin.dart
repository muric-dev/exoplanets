import 'package:architecture_rules/layer_imports.dart';
import 'package:vaixell/plugin.dart';

Future<void> main() => Plugin(const [LayerImportsRule()]).serve();
