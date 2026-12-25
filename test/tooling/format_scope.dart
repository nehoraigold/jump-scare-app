import 'dart:io';

final _formatCommand = RegExp(r'dart format\s+([^`#\n]*)');

/// The directories named by the first `dart format` command in [text].
///
/// Flags are skipped wherever they appear, and a trailing `# comment` or a
/// closing backtick ends the command. Throws a [StateError] naming [source]
/// when there is no command or it names no directory, so a renamed step can't
/// make a drift check pass on an empty list.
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
/// Hidden directories and `build/` hold tool or build output, not committed
/// source, so they are skipped.
Set<String> dartTopLevelDirectories(Directory root) => root
    .listSync()
    .whereType<Directory>()
    .map(_name)
    .where((name) => !name.startsWith('.') && name != 'build')
    .where((name) => _holdsDart(Directory('${root.path}/$name')))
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

bool _holdsDart(Directory directory) => directory
    .listSync(recursive: true)
    .whereType<File>()
    .any((file) => file.path.endsWith('.dart'));
