import 'lcov_summary.dart';

class CoverageGate {
  const CoverageGate(this.minimumPercent);

  final int minimumPercent;

  // The exact ratio is compared, so 9.78% never rounds up to pass a 10% gate.
  bool passes(LcovSummary summary) =>
      summary.linesFound > 0 && summary.percent >= minimumPercent;

  String describe(LcovSummary summary) {
    if (summary.linesFound == 0) {
      return 'Coverage report has no lines to measure. '
          'Run `flutter test --coverage` first.';
    }
    final percent = summary.percent.toStringAsFixed(1);
    final counts = '${summary.linesHit}/${summary.linesFound}';
    final verdict = passes(summary) ? 'passed' : 'FAILED';
    return 'Line coverage: $percent% ($counts), gate: $minimumPercent% '
        '- $verdict';
  }
}
