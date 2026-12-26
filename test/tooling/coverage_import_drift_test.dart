import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_import_drift.dart';

List<String> _problems({
  Set<String> lib = const {'a.dart', 'b.dart'},
  required Set<String> imported,
  List<String> excluded = const [],
}) => CoverageImportDrift(
  libFiles: lib,
  importedFiles: imported,
  excluded: excluded,
).problems;

void main() {
  test('AC-7: no problems when every lib file is imported', () {
    expect(_problems(imported: {'a.dart', 'b.dart'}), isEmpty);
  });

  test('AC-13: a missing import names the file and says to regenerate', () {
    expect(_problems(imported: {'a.dart'}), [
      "the coverage imports lack 'b.dart': regenerate the coverage imports",
    ]);
  });

  test('AC-13: a stale import of a deleted file says to regenerate', () {
    expect(_problems(imported: {'a.dart', 'b.dart', 'gone.dart'}), [
      "the coverage imports load unmeasured 'gone.dart': "
          'regenerate the coverage imports',
    ]);
  });

  test('AC-7: an excluded file needs no import and must not have one', () {
    expect(_problems(imported: {'a.dart'}, excluded: ['b.dart']), isEmpty);
    expect(_problems(imported: {'a.dart', 'b.dart'}, excluded: ['b.dart']), [
      "the coverage imports load unmeasured 'b.dart': "
          'regenerate the coverage imports',
    ]);
  });

  test('AC-13: no message asks for a hand edit of the coverage test', () {
    final messages = _problems(imported: {'a.dart', 'gone.dart'}).join('\n');

    expect(messages, contains('regenerate the coverage imports'));
    expect(messages, isNot(contains('the coverage test')));
  });

  test('E-8: an exclusion that matches no lib file fails', () {
    expect(
      _problems(imported: {'a.dart', 'b.dart'}, excluded: ['old.g.dart']),
      ["remove 'old.g.dart' from excludedFromCoverage: no such file in lib/"],
    );
  });
}
