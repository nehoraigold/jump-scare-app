import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'architecture/design_token_check.dart';
import 'architecture/source_file.dart';

/// Names that went away with the E1234 timer panel (#105).
const _removedNames = [
  'E1234',
  'PlaybackComponent',
  'timerPanelMaxWidth',
  'countdownFontFamily',
];

void main() {
  test('AC-3: no widget under lib/ui/ hard-codes a design value', () {
    final problems = const DesignTokenCheck().problemsIn(
      SourceFile.allUnder('lib'),
    );

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('#105 AC-26: nothing in lib/ or pubspec.yaml names the old panel', () {
    final sources = {
      for (final file in SourceFile.allUnder('lib'))
        'lib/${file.libPath}': file.source,
      'pubspec.yaml': File('pubspec.yaml').readAsStringSync(),
    };

    for (final MapEntry(key: path, value: source) in sources.entries) {
      for (final name in _removedNames) {
        expect(source, isNot(contains(name)), reason: '$path names $name');
      }
    }
  });

  test('#105 AC-26: the app bundles no font files of its own', () {
    expect(File('pubspec.yaml').readAsStringSync(), isNot(contains('fonts:')));
    expect(Directory('fonts').existsSync(), isFalse);
  });
}
