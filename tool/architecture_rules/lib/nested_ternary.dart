import 'dart:io';

import 'package:vaixell/vaixell.dart';

/// Rejects a ternary written inside a call, a list, a string or another
/// ternary. It goes above, in a variable such as `effectiveDistance`.
///
/// After a `=>` there's no room above for a variable, so a ternary may stay
/// there: restructuring the code to move it would be harder to read.
///
/// vaixell doesn't tell ternaries from other expressions, so this looks for
/// them in the text, where `dart format` puts a space on both sides of a
/// ternary's `?` and never on both sides of a type's.
final class const NestedTernaryRule() extends Rule {
  static final _ternary = RegExp(r'(?<=\s)\?(?=\s)');

  @override
  String get id => 'nested-ternary';

  @override
  bool shouldCheck(DartFile file) => file.packagePath.startsWith('lib/');

  @override
  List<Finding> check(DartFile file) {
    // Plugins run from their own folder, `tool/architecture_rules`.
    final source = File('../../${file.path}').readAsStringSync();
    return [
      for (final match in _ternary.allMatches(source))
        if (_isNested(source, match.start))
          Finding(
            offset: match.start,
            message:
                'Declare this ternary above, in a variable such as '
                '`effectiveDistance`, and use the variable here.',
          ),
    ];
  }

  /// Walks back from the `?` at [index] to the start of its statement, through
  /// everything that contains it.
  bool _isNested(String source, int index) {
    var isInBrackets = false;
    // Brackets that open and close before the ternary don't contain it.
    var closed = 0;
    // Nor does what comes before a comma, such as the previous argument.
    var isBeforeComma = false;

    for (var i = index - 1; i > 0; i--) {
      final character = source[i];
      if (')]}'.contains(character)) {
        closed++;
      } else if ('([{'.contains(character)) {
        if (closed > 0) {
          closed--;
        } else if (character == '{' && source[i - 1] != r'$') {
          return isInBrackets;
        } else {
          isInBrackets = true;
          isBeforeComma = false;
        }
      } else if (closed == 0) {
        if (character == ';') return isInBrackets;
        if (character == ',') isBeforeComma = true;
        if (isBeforeComma) continue;
        if (source.startsWith('=>', i)) return false;
        if (_ternary.matchAsPrefix(source, i) != null) return true;
      }
    }
    return isInBrackets;
  }
}
