import 'package:vaixell/vaixell.dart';

/// Keeps `ref.read` out of `build`, where a widget would miss later changes.
///
/// vaixell can't tell a callback from the rest of `build`, so the only form it
/// accepts there is the one callbacks need: `ref.read(provider.notifier).act()`.
/// A callback that needs more goes in its own method.
final class const ReadInBuildRule() extends Rule {
  @override
  String get id => 'read-in-build';

  @override
  bool shouldCheck(DartFile file) =>
      file.directories.contains('views') ||
      file.directories.contains('widgets');

  @override
  List<Finding> check(DartFile file) {
    return [
      for (final expression in file.expressions)
        if (expression
            case MethodCall(
              name: 'read',
              target: Reference(name: 'ref', target: null),
              member: Method(name: 'build'),
            )
            when !_isCalledAtOnce(file, expression))
          Finding.at(
            expression,
            message:
                "`ref.read` in `build` doesn't rebuild the widget. Use "
                '`ref.watch` for what it shows, and call '
                '`ref.read(provider.notifier).action()` inside the callback.',
          ),
    ];
  }

  /// Whether a method is called on what [read] returns, as `retry` in
  /// `ref.read(planetsProvider.notifier).retry()`.
  bool _isCalledAtOnce(DartFile file, MethodCall read) => file.expressions.any(
    (expression) => switch (expression) {
      MethodCall(target: MethodCall(name: 'read', :final offset)) =>
        offset == read.offset,
      _ => false,
    },
  );
}
