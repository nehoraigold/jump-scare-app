import 'dart:io';

import 'architecture_check.dart';
import 'source_file.dart';

/// A throwaway project folder for planting files the real `lib/` must never
/// contain.
final class TempProject {
  TempProject() : root = Directory.systemTemp.createTempSync('arch_test_');

  final Directory root;

  String get libRoot => '${root.path}/lib';

  /// Writes [source] to [path], relative to the project root.
  File write(String path, String source) => File('${root.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(source);

  /// Writes one directive per entry of [uris] to [libPath] under `lib/`.
  SourceFile importing(String libPath, List<String> uris) {
    final source = uris.map((uri) => "import '$uri';\n").join();
    return SourceFile(write('lib/$libPath', source), libRoot: libRoot);
  }

  List<String> problems() =>
      const ArchitectureCheck().problemsIn(SourceFile.allUnder(libRoot));

  void delete() => root.deleteSync(recursive: true);
}
