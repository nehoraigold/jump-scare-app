import 'dart:io';

final _formatCommand = RegExp(r'dart format\s+([^`#\n]*)');

/// The directories named by the first `dart format` command in [text].
///
/// Throws a [StateError] naming [source] rather than returning an empty set, so
/// a renamed step can't make a drift check pass on an empty list.
Set<String> formatDirectories(String text, {required String source}) {
  final match = _formatCommand.firstMatch(text);
  if (match == null) {
    throw StateError('No `dart format` command found in $source');
  }
  final directories = match
      .group(1)!
      .split(RegExp(r'\s+'))
      .where((token) => token.isNotEmpty && !token.startsWith('-'))
      .toSet();
  if (directories.isEmpty) {
    throw StateError('The `dart format` command in $source names no directory');
  }
  return directories;
}

/// Top-level directories under [root] that hold at least one `.dart` file.
///
/// Hidden directories, symlinks and `build/` hold tool or build output, not
/// committed source, so they are skipped. Flutter links native plugins' Dart
/// packages inside the platform folders, for example in `ios/.symlinks/`.
Set<String> dartTopLevelDirectories(Directory root) => root
    .listSync(followLinks: false)
    .whereType<Directory>()
    .where((directory) => !_isHidden(directory) && _name(directory) != 'build')
    .where(_holdsDart)
    .map(_name)
    .toSet();

/// Names of `.dart` files directly in [root], which no directory list covers.
Set<String> dartFilesAtRoot(Directory root) => root
    .listSync()
    .whereType<File>()
    .map(_name)
    .where((name) => name.endsWith('.dart'))
    .toSet();

String _name(FileSystemEntity entity) =>
    entity.uri.pathSegments.lastWhere((segment) => segment.isNotEmpty);

bool _isHidden(Directory directory) => _name(directory).startsWith('.');

bool _holdsDart(Directory directory) => directory
    .listSync(followLinks: false)
    .any(
      (entity) => switch (entity) {
        File() => entity.path.endsWith('.dart'),
        Directory() => !_isHidden(entity) && _holdsDart(entity),
        _ => false,
      },
    );
