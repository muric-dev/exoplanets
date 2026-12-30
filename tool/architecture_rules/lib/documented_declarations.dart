import 'dart:io';

import 'package:vaixell/vaixell.dart';

/// Requires a `///` comment above every public class, enum and provider, and
/// rejects the ones that only repeat the name.
final class const DocumentedDeclarationsRule() extends Rule {
  /// How many words a comment needs besides the name's and [_filler].
  static const _minimumNewWords = 2;

  /// Words that say nothing about a declaration.
  static const _filler =
      'a an the this that it its is are be of for to in on and or with by '
      'from as at class widget provider screen model data object represent '
      'use used contain todo';

  @override
  String get id => 'documented-declarations';

  @override
  bool shouldCheck(DartFile file) => file.packagePath.startsWith('lib/');

  @override
  List<Finding> check(DartFile file) {
    // vaixell doesn't give comments to its rules, so this reads the file.
    // Plugins run from their own folder, `tool/architecture_rules`.
    final lines = File('../../${file.path}').readAsLinesSync();

    return [
      for (final declaration in file.declarations)
        if (_publicName(declaration) case final name?)
          if (_problem(
                name,
                _commentAbove(lines, file.lineAt(declaration.offset)),
              )
              case final message?)
            Finding.at(declaration, message: message),
    ];
  }

  String? _publicName(Declaration declaration) => switch (declaration) {
    ExtensionDeclaration() || TopLevelFunction() => null,
    TypeDeclaration(:final name?) ||
    TopLevelVariable(:final name) when !name.startsWith('_') => name,
    _ => null,
  };

  /// The `///` comment above the declaration named on [line], past its
  /// annotations and the rest of its header, or `null` without one.
  String? _commentAbove(List<String> lines, int line) {
    final comment = <String>[];
    for (final above in lines.take(line - 1).toList().reversed) {
      final text = above.trim();
      if (text.startsWith('///')) {
        comment.add(text);
      } else if (comment.isNotEmpty ||
          text.isEmpty ||
          text.endsWith(';') ||
          text.endsWith('}')) {
        break;
      }
    }
    return comment.isEmpty ? null : comment.join(' ');
  }

  String? _problem(String name, String? comment) {
    if (comment == null) {
      return 'Say what `$name` is for in a `///` comment above it.';
    }
    final newWords = _words(comment)
        .difference(_words(name))
        .difference(_words(_filler));
    return newWords.length < _minimumNewWords
        ? 'The comment above `$name` only repeats the name. Say why it '
              'exists, or a limit or surprise it has.'
        : null;
  }

  /// The words of [text], splitting names such as `PlanetTile`, in lower case
  /// and without a final `s`, so plurals count as the same word.
  Set<String> _words(String text) => {
    for (final match in RegExp('[A-Z]?[a-z]+|[A-Z]+(?![a-z])').allMatches(text))
      match[0]!.toLowerCase().replaceFirst(RegExp(r's$'), ''),
  };
}
