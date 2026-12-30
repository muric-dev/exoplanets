import 'package:architecture_rules/documented_declarations.dart';
import 'package:architecture_rules/layer_imports.dart';
import 'package:architecture_rules/nested_ternary.dart';
import 'package:architecture_rules/patrol_location.dart';
import 'package:architecture_rules/read_in_build.dart';
import 'package:vaixell/plugin.dart';

Future<void> main() => Plugin(const [
  DocumentedDeclarationsRule(),
  LayerImportsRule(),
  NestedTernaryRule(),
  PatrolLocationRule(),
  ReadInBuildRule(),
]).serve();
