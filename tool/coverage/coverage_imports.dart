import 'dart:io';

import 'coverage_import_drift.dart';
import 'coverage_imports_file.dart';
import 'lib_files.dart';

/// Writes the imports test for every measured file in [lib] to [target],
/// replacing whatever was there.
void writeCoverageImports({
  required Directory lib,
  required File target,
  required List<String> excluded,
}) {
  final measured = libFiles(lib).difference(excluded.toSet());
  target
    ..createSync(recursive: true)
    ..writeAsStringSync(const CoverageImportsFile().render(measured));
}

/// Why [generated] would let a `lib/` file drop out of the coverage total, or
/// an empty list when it imports exactly the measured files.
List<String> coverageImportProblems({
  required Directory lib,
  required File generated,
  required List<String> excluded,
}) {
  if (!generated.existsSync()) {
    return ['No coverage imports at ${generated.path}'];
  }
  final imported = const CoverageImportsFile().importedPaths(
    generated.readAsStringSync(),
  );
  return CoverageImportDrift(
    libFiles: libFiles(lib),
    importedFiles: imported,
    excluded: excluded,
  ).problems;
}
