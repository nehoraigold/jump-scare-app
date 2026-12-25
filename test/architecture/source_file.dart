import 'dart:convert';
import 'dart:io';

import 'layer.dart';

final _directive = RegExp(
  r'''^\s*(import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

String _normalized(String path) => path.replaceAll(r'\', '/');

/// A Dart file under a `lib/` folder, read lazily.
final class SourceFile {
  /// [libRoot] is the `lib/` folder that [file] sits under.
  SourceFile(this.file, {String libRoot = 'lib'})
    : libPath = _relativePath(file.path, libRoot);

  final File file;

  /// [file]'s path relative to `lib/`, always with `/` separators.
  final String libPath;

  late final String _source = file.readAsStringSync();

  /// Every `.dart` file under [libRoot], recursively.
  static List<SourceFile> allUnder(String libRoot) =>
      Directory(libRoot)
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .map((file) => SourceFile(file, libRoot: libRoot))
          .toList();

  Layer? get layer => Layer.ofPath(libPath);

  int get lineCount => const LineSplitter().convert(_source).length;

  /// Every `import` and `export` URI, with relative ones resolved to
  /// `package:` URIs.
  Iterable<Uri> get imports {
    final self = Uri.parse('package:${Layer.package}/$libPath');
    return _directive
        .allMatches(_source)
        .map((match) => self.resolve(match.group(2)!));
  }

  Iterable<Layer> get importedLayers => imports.map(Layer.ofUri).nonNulls;

  /// Every `package:` URI outside this app.
  Iterable<String> get importedPackages => imports
      .where((uri) => uri.isScheme('package'))
      .where((uri) => uri.pathSegments.first != Layer.package)
      .map((uri) => uri.toString());

  static String _relativePath(String path, String libRoot) {
    final root = _normalized(libRoot).replaceFirst(RegExp(r'/$'), '');
    final normalized = _normalized(path);
    if (!normalized.startsWith('$root/')) {
      throw ArgumentError.value(path, 'path', 'is not under $libRoot');
    }
    return normalized.substring(root.length + 1);
  }
}
