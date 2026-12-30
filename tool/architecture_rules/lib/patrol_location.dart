import 'dart:io';

import 'package:vaixell/vaixell.dart';

/// Keeps Patrol flows in `patrol_test/`, the folder where Patrol looks for
/// them.
///
/// Widget tests stay in `test/`, since they use `patrol_finders` instead.
final class const PatrolLocationRule() extends PackageRule {
  /// The folders where a flow could end up by mistake.
  static const _wrongFolders = ['lib', 'test', 'integration_test'];

  @override
  String get id => 'patrol-location';

  @override
  List<PackageFinding> check(DartPackage package) => [
    for (final folder in _wrongFolders)
      for (final path in _dartFiles(package, folder))
        for (final (index, line) in File(
          '../../$path',
        ).readAsLinesSync().indexed)
          if (line.startsWith(RegExp('''import ['"]package:patrol/''')))
            PackageFinding(
              path: path,
              line: index + 1,
              column: 1,
              message:
                  'Patrol flows go in `patrol_test/`. A widget test imports '
                  '`package:patrol_finders/patrol_finders.dart` instead.',
            ),
  ];

  /// The Dart files in [folder], relative to the repository root.
  ///
  /// vaixell only reads `lib/`, so this looks on disk. Plugins run from their
  /// own folder, `tool/architecture_rules`.
  Iterable<String> _dartFiles(DartPackage package, String folder) {
    final path = package.path.isEmpty ? folder : '${package.path}/$folder';
    final directory = Directory('../../$path');
    if (!directory.existsSync()) return const [];
    return [
      for (final entity in directory.listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart'))
          entity.path.substring('../../'.length),
    ];
  }
}
