import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_gate.dart';
import '../../tool/coverage/lcov_summary.dart';

const _gate = CoverageGate(23);

LcovSummary _summary(int hit, int found) =>
    LcovSummary(linesFound: found, linesHit: hit);

Iterable<File> _dartFilesUnder(String directory) =>
    Directory(directory)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

void main() {
  test('AC-5: coverage exactly at the gate passes', () {
    expect(_gate.passes(_summary(23, 100)), isTrue);
  });

  test('AC-5: coverage just below the gate fails', () {
    expect(_gate.passes(_summary(22, 100)), isFalse);
  });

  test('AC-6: the message names the percent, counts and gate', () {
    expect(
      _gate.describe(_summary(22, 100)),
      'Line coverage: 22.0% (22/100), gate: 23% - FAILED',
    );
    expect(_gate.describe(_summary(52, 222)), contains('23.4% (52/222)'));
  });

  test('E-3: a report with no lines fails with a message', () {
    expect(_gate.passes(_summary(0, 0)), isFalse);
    expect(_gate.describe(_summary(0, 0)), contains('no lines'));
    expect(const CoverageGate(0).passes(_summary(0, 0)), isFalse);
  });

  test('E-6: 22 of 225 lines (9.78%) fails a 10% gate', () {
    expect(const CoverageGate(10).passes(_summary(22, 225)), isFalse);
  });

  test('AC-8: only coverage_config.dart defines the gate', () {
    final definition = RegExp(r'\bminimumLineCoveragePercent\s*=');
    final definers = [
      ..._dartFilesUnder('lib'),
      ..._dartFilesUnder('test'),
      ..._dartFilesUnder('tool'),
    ].where((file) => definition.hasMatch(file.readAsStringSync()));

    expect(definers.map((file) => file.path.replaceAll(r'\', '/')), [
      'tool/coverage/coverage_config.dart',
    ]);
  });
}
