import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_check.dart';
import '../../tool/coverage/coverage_gate.dart';

const _gate = CoverageGate(50);

void main() {
  late Directory temp;
  late StringBuffer output;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('coverage_check_test');
    output = StringBuffer();
  });

  tearDown(() => temp.deleteSync(recursive: true));

  File writeReport(String lcov) =>
      File('${temp.path}/lcov.info')..writeAsStringSync(lcov);

  int check(File report, {List<String> excluded = const []}) =>
      checkCoverageReport(report, output, gate: _gate, excluded: excluded);

  test('AC-6: a report below the gate exits 1 and names the numbers', () {
    final report = writeReport('SF:lib/a.dart\nDA:1,1\nDA:2,0\nDA:3,0\n');

    expect(check(report), 1);
    expect(output.toString(), contains('33.3% (1/3), gate: 50%'));
  });

  test('AC-6: a report at or above the gate exits 0', () {
    final report = writeReport('SF:lib/a.dart\nDA:1,1\nDA:2,0\n');

    expect(check(report), 0);
    expect(output.toString(), contains('50.0% (1/2), gate: 50%'));
  });

  test('E-2: a missing report exits 1 with a clear message', () {
    expect(check(File('${temp.path}/missing.info')), 1);
    expect(output.toString(), contains('No coverage report at'));
  });

  test('E-3: an empty report exits 1', () {
    expect(check(writeReport('')), 1);
    expect(output.toString(), contains('no lines'));
  });

  test('AC-9: import problems fail before a passing report is read', () {
    final report = writeReport('SF:lib/a.dart\nDA:1,1\n');

    final code = checkCoverageReport(
      report,
      output,
      gate: _gate,
      importProblems: ['No coverage imports at test/generated/x.dart'],
    );

    expect(code, 1);
    expect(output.toString(), contains('No coverage imports at'));
    expect(output.toString(), contains(regenerateHint));
    expect(output.toString(), isNot(contains('Line coverage')));
    expect(
      regenerateHint,
      'Run dart run tool/generate_coverage_imports.dart '
      'before flutter test --coverage',
    );
  });

  test('AC-12: an imported but untested file counts as 0% of the total', () {
    final report = writeReport(
      'SF:lib/tested.dart\nDA:1,1\nend_of_record\n'
      'SF:lib/untested.dart\nDA:1,0\nDA:2,0\nend_of_record\n',
    );

    expect(check(report), 1);
    expect(output.toString(), contains('33.3% (1/3)'));
  });

  test('E-3: a report whose every file is excluded exits 1', () {
    final report = writeReport('SF:lib/a.g.dart\nDA:1,1\n');

    expect(check(report, excluded: ['a.g.dart']), 1);
  });
}
