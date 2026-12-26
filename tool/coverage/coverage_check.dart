import 'dart:io';

import 'coverage_gate.dart';
import 'lcov_summary.dart';

const regenerateHint =
    'Run dart run tool/generate_coverage_imports.dart '
    'before flutter test --coverage';

/// Returns the process exit code: 0 when [report] meets [gate], 1 otherwise.
///
/// [importProblems] are checked first: with stale or missing coverage imports,
/// untested files are left out of [report], so no total from it can pass.
int checkCoverageReport(
  File report,
  StringSink out, {
  required CoverageGate gate,
  List<String> excluded = const [],
  List<String> importProblems = const [],
}) {
  if (importProblems.isNotEmpty) {
    importProblems.forEach(out.writeln);
    out.writeln(regenerateHint);
    return 1;
  }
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
