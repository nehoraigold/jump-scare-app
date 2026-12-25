import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/lcov_summary.dart';

String _record(String path, List<int> hits, {String summary = ''}) => [
      'SF:$path',
      for (var i = 0; i < hits.length; i++) 'DA:${i + 1},${hits[i]}',
      if (summary.isNotEmpty) summary,
      'end_of_record',
    ].join('\n');

void main() {
  test('AC-1: totals every DA line across files', () {
    final lcov = [
      _record('lib/a.dart', [1, 0, 3]),
      _record('lib/b.dart', [0, 0]),
      _record('lib/c.dart', [5, 5, 0, 2, 0]),
    ].join('\n');

    final summary = LcovSummary.parse(lcov);

    expect(summary.linesFound, 10);
    expect(summary.linesHit, 5);
    expect(summary.percent, 50);
  });

  test('AC-2: a file with no hits counts as found but not hit', () {
    final lcov = [
      _record('lib/tested.dart', [1, 1]),
      _record('lib/untested.dart', [0, 0, 0]),
    ].join('\n');

    final summary = LcovSummary.parse(lcov);

    expect(summary.linesFound, 5);
    expect(summary.linesHit, 2);
  });

  test('AC-3: DA lines win over missing or wrong LF/LH lines', () {
    final lcov = [
      _record('lib/a.dart', [1, 0], summary: 'LF:10\nLH:10'),
      _record('lib/b.dart', [1, 1]),
    ].join('\n');

    final summary = LcovSummary.parse(lcov);

    expect(summary.linesFound, 4);
    expect(summary.linesHit, 3);
  });

  group('AC-4: exclusions', () {
    final lcov = [
      _record('lib/model/movie.g.dart', [1, 1]),
      _record('lib/model/movie.dart', [1, 0]),
      _record('lib/other/movie.g.dart', [0]),
      _record('lib/model/not_movie.g.dart', [0]),
    ].join('\n');

    test('drops only the exact excluded file', () {
      final summary = LcovSummary.parse(
        lcov,
        excluded: ['model/movie.g.dart'],
      );

      expect(summary.linesFound, 4);
      expect(summary.linesHit, 1);
    });

    test('matches absolute and Windows paths to lib/', () {
      final absolute = [
        _record('/repo/lib/model/movie.g.dart', [1]),
        _record(r'C:\repo\lib\model\movie.g.dart', [1]),
        _record('/repo/sublib/model/movie.g.dart', [0]),
      ].join('\n');

      final summary = LcovSummary.parse(
        absolute,
        excluded: ['model/movie.g.dart'],
      );

      expect(summary.linesFound, 1);
    });

    test('drops nothing when the list is empty', () {
      expect(LcovSummary.parse(lcov).linesFound, 6);
    });
  });

  test('E-1: empty input gives 0% without dividing by zero', () {
    for (final lcov in ['', 'end_of_record\nend_of_record\n']) {
      final summary = LcovSummary.parse(lcov);

      expect(summary.linesFound, 0);
      expect(summary.percent, 0);
    }
  });

  test('E-4: malformed DA lines are ignored', () {
    const lcov = 'SF:lib/a.dart\nDA:1\nDA:2,\nDA:3,x\nDA:4,1\nend_of_record';

    final summary = LcovSummary.parse(lcov);

    expect(summary.linesFound, 1);
    expect(summary.linesHit, 1);
  });

  test('E-4: CRLF line endings give the same totals as LF', () {
    final lcov = _record('lib/a.dart', [1, 0, 2]);

    final crlf = LcovSummary.parse(lcov.replaceAll('\n', '\r\n'));

    expect(crlf.linesFound, 3);
    expect(crlf.linesHit, 2);
  });

  test('E-4: a DA checksum field does not hide the line', () {
    const lcov = 'SF:lib/a.dart\nDA:1,3,abc123\nend_of_record';

    expect(LcovSummary.parse(lcov).linesHit, 1);
  });

  test('E-5: a line counts once however many hits it has', () {
    final summary = LcovSummary.parse(_record('lib/a.dart', [1, 1000000]));

    expect(summary.linesHit, 2);
  });

  test('E-7: a file listed twice counts each record independently', () {
    final lcov = [
      _record('lib/a.dart', [1, 0]),
      _record('lib/a.dart', [1, 1]),
    ].join('\n');

    final summary = LcovSummary.parse(lcov);

    expect(summary.linesFound, 4);
    expect(summary.linesHit, 3);
  });
}
