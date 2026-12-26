/// The only place that knows the generated coverage imports file's format: it
/// writes the file and reads it back.
class CoverageImportsFile {
  const CoverageImportsFile();

  static const packageName = 'jump_scare_app';

  static final _packageImport = RegExp(
    "^\\s*import 'package:$packageName/(.+)';\\s*\$",
    multiLine: true,
  );

  static const _emptyMain = 'void main() {}\n';

  /// Formatted Dart source: one sorted package import per entry of
  /// [libPaths], then an empty `main`, because loading the libraries is the
  /// point.
  String render(Set<String> libPaths) {
    final imports = (libPaths.toList()..sort())
        .map((path) => "import 'package:$packageName/$path';\n")
        .join();
    return imports.isEmpty ? _emptyMain : '$imports\n$_emptyMain';
  }

  /// The `lib/`-relative paths imported by [source], the inverse of [render].
  Set<String> importedPaths(String source) =>
      _packageImport.allMatches(source).map((match) => match.group(1)!).toSet();
}
