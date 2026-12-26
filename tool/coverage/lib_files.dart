import 'dart:io';

/// `lib/`-relative paths of every `.dart` file under [lib], using `/` on every
/// OS. A missing [lib] has no files, so the drift check then reports every
/// generated import as stale instead of crashing.
Set<String> libFiles(Directory lib) {
  if (!lib.existsSync()) return {};
  return lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .map((file) => libRelativePath(file.path, libRoot: lib.path))
      .toSet();
}

/// [path] relative to [libRoot], with `\` turned into `/` so Windows paths
/// match the `package:` URIs.
String libRelativePath(String path, {required String libRoot}) {
  final root = libRoot.replaceAll(r'\', '/');
  final prefix = root.endsWith('/') ? root : '$root/';
  final normalized = path.replaceAll(r'\', '/');
  if (!normalized.startsWith(prefix)) {
    throw ArgumentError.value(path, 'path', 'is not under $libRoot');
  }
  return normalized.substring(prefix.length);
}
