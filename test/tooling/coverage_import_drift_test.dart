import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_import_drift.dart';

List<String> _problems({
  Set<String> lib = const {'a.dart', 'b.dart'},
  required Set<String> imported,
  List<String> excluded = const [],
}) =>
    CoverageImportDrift(
      libFiles: lib,
      importedFiles: imported,
      excluded: excluded,
    ).problems;

void main() {
  test('AC-7: no problems when every lib file is imported', () {
    expect(_problems(imported: {'a.dart', 'b.dart'}), isEmpty);
  });

  test('AC-7: a forgotten import names the line to add', () {
    expect(_problems(imported: {'a.dart'}), [
      "add import 'package:jump_scare_app/b.dart'; to the coverage test",
    ]);
  });

  test('AC-7: a stale import of a deleted file fails', () {
    expect(_problems(imported: {'a.dart', 'b.dart', 'gone.dart'}), [
      "remove import 'package:jump_scare_app/gone.dart'; "
          'from the coverage test',
    ]);
  });

  test('AC-7: an excluded file needs no import and must not have one', () {
    expect(_problems(imported: {'a.dart'}, excluded: ['b.dart']), isEmpty);
    expect(
      _problems(imported: {'a.dart', 'b.dart'}, excluded: ['b.dart']),
      [
        "remove import 'package:jump_scare_app/b.dart'; "
            'from the coverage test',
      ],
    );
  });

  test('E-8: an exclusion that matches no lib file fails', () {
    expect(
      _problems(imported: {'a.dart', 'b.dart'}, excluded: ['old.g.dart']),
      ["remove 'old.g.dart' from excludedFromCoverage: no such file in lib/"],
    );
  });
}
