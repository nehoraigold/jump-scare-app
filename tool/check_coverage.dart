import 'dart:io';

import 'coverage/coverage_check.dart';
import 'coverage/coverage_config.dart';
import 'coverage/coverage_gate.dart';
import 'coverage/coverage_imports.dart';

const _defaultReportPath = 'coverage/lcov.info';

void main(List<String> arguments) {
  final reportPath = arguments.isEmpty ? _defaultReportPath : arguments.first;
  exitCode = checkCoverageReport(
    File(reportPath),
    stdout,
    gate: const CoverageGate(minimumLineCoveragePercent),
    excluded: excludedFromCoverage,
    importProblems: coverageImportProblems(
      lib: Directory('lib'),
      generated: File(coverageImportsPath),
      excluded: excludedFromCoverage,
    ),
  );
}
