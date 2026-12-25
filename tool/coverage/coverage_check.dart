import 'dart:io';

import 'coverage_gate.dart';
import 'lcov_summary.dart';

/// Returns the process exit code: 0 when [report] meets [gate], 1 otherwise.
int checkCoverageReport(
  File report,
  StringSink out, {
  required CoverageGate gate,
  List<String> excluded = const [],
}) {
  if (!report.existsSync()) {
    out.writeln(
      'No coverage report at ${report.path}. '
      'Run `flutter test --coverage` first.',
    );
    return 1;
  }
  final summary = LcovSummary.parse(
    report.readAsStringSync(),
    excluded: excluded,
  );
  out.writeln(gate.describe(summary));
  return gate.passes(summary) ? 0 : 1;
}
