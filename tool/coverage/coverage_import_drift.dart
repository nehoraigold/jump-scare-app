/// Compares the libraries a coverage test imports with the files in `lib/`,
/// so a file nobody imports can't silently drop out of the coverage total.
class CoverageImportDrift {
  const CoverageImportDrift({
    required this.libFiles,
    required this.importedFiles,
    required this.excluded,
  });

  /// Paths relative to `lib/`, as in `package:jump_scare_app/<path>`.
  final Set<String> libFiles;
  final Set<String> importedFiles;
  final List<String> excluded;

  List<String> get problems => [
        for (final path in _sorted(_measured.difference(importedFiles)))
          "add import 'package:jump_scare_app/$path'; to the coverage test",
        for (final path in _sorted(importedFiles.difference(_measured)))
          "remove import 'package:jump_scare_app/$path'; from the coverage test",
        for (final entry in _sorted(excluded.toSet().difference(libFiles)))
          "remove '$entry' from excludedFromCoverage: no such file in lib/",
      ];

  Set<String> get _measured => libFiles.difference(excluded.toSet());

  static List<String> _sorted(Set<String> paths) => paths.toList()..sort();
}
