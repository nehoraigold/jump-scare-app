/// Line totals from an lcov report, counted from its `DA` records so a
/// missing or wrong `LF`/`LH` summary can't skew them.
class LcovSummary {
  const LcovSummary({required this.linesFound, required this.linesHit});

  factory LcovSummary.parse(String lcov, {List<String> excluded = const []}) {
    var found = 0;
    var hit = 0;
    var skipping = false;
    for (final line in lcov.split('\n').map((line) => line.trim())) {
      if (line.startsWith(_sourceFile)) {
        skipping = _isExcluded(line.substring(_sourceFile.length), excluded);
        continue;
      }
      final hits = skipping ? null : _hitsOf(line);
      if (hits == null) continue;
      found++;
      if (hits > 0) hit++;
    }
    return LcovSummary(linesFound: found, linesHit: hit);
  }

  final int linesFound;
  final int linesHit;

  double get percent => linesFound == 0 ? 0 : linesHit * 100 / linesFound;

  static const _sourceFile = 'SF:';
  static final _lineData = RegExp(r'^DA:\d+,(\d+)(,.*)?$');

  static bool _isExcluded(String path, List<String> excluded) {
    final normalized = path.replaceAll(r'\', '/');
    return excluded.any(
      (entry) =>
          normalized == 'lib/$entry' || normalized.endsWith('/lib/$entry'),
    );
  }

  // Malformed DA records are ignored rather than guessed at.
  static int? _hitsOf(String line) {
    final match = _lineData.firstMatch(line);
    return match == null ? null : int.parse(match.group(1)!);
  }
}
