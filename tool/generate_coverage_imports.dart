import 'dart:io';

import 'coverage/coverage_config.dart';
import 'coverage/coverage_imports.dart';

void main() {
  writeCoverageImports(
    lib: Directory('lib'),
    target: File(coverageImportsPath),
    excluded: excludedFromCoverage,
  );
  stdout.writeln('Wrote $coverageImportsPath');
}
