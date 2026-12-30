import 'package:vaixell/vaixell.dart';

/// Keeps dependencies pointing inward: views and widgets → providers → data.
final class const LayerImportsRule() extends Rule with ChecksDirectives {
  /// What each folder of a feature can't import.
  static const Map<String, Set<String>> _forbiddenLayers = {
    'views': {'data'},
    'widgets': {'data'},
    'providers': {'views', 'widgets'},
    'data': {'providers', 'views', 'widgets'},
    'models': {'data', 'providers', 'views', 'widgets'},
  };

  /// Packages that only `data/` and `common/` can import.
  static const Set<String> _dataPackages = {'dio', 'drift', 'drift_flutter'};

  /// Folders of `lib/` that aren't features.
  static const Set<String> _shared = {'common', 'l10n'};

  @override
  String get id => 'layer-imports';

  @override
  bool shouldCheck(DartFile file) => file.packagePath.startsWith('lib/');

  @override
  Finding? checkDirective(DartFile file, Directive directive) {
    final message = _violation(_LibPath(file.packagePath), directive);
    return message == null ? null : Finding.at(directive, message: message);
  }

  String? _violation(_LibPath from, Directive directive) {
    final package = Uri.tryParse(directive.uri)?.pathSegments.firstOrNull;
    if (directive.kind == UriKind.package && _dataPackages.contains(package)) {
      return from.layer == 'data' || from.folder == 'common'
          ? null
          : 'Only `data/` and `common/` can import `package:$package`.';
    }

    final path = directive.path;
    if (path == null) return null;
    final to = _LibPath(path);

    if (from.folder == 'common' && !_shared.contains(to.folder)) {
      return '`common/` can\'t import the feature `${to.folder}/`.';
    }
    if (directive is Export && from.layer == null && to.layer == 'data') {
      return 'A barrel file can\'t export `data/`.';
    }
    if (_forbiddenLayers[from.layer]?.contains(to.layer) ?? false) {
      return '`${from.layer}/` can\'t import `${to.layer}/`.';
    }
    return null;
  }
}

/// A path such as `lib/planets/data/planets_repository.dart`.
extension type _LibPath(String path) {
  List<String> get _folders => path.split('/')..removeLast();

  /// The folder of `lib/`, such as `planets`.
  String? get folder => _folders.elementAtOrNull(1);

  /// The folder of the feature, such as `data`.
  String? get layer => folder == 'common' ? null : _folders.elementAtOrNull(2);
}
