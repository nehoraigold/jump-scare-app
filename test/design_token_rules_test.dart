import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';

import 'architecture/design_token_check.dart';
import 'architecture/pubspec_fonts.dart';
import 'architecture/source_file.dart';

const _family = AppTypography.countdownFontFamily;

void main() {
  test('AC-3: no widget under lib/ui/ hard-codes a design value', () {
    final problems = const DesignTokenCheck().problemsIn(
      SourceFile.allUnder('lib'),
    );

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('AC-4: pubspec.yaml declares the countdown font family', () {
    final families = fontFamiliesIn(File('pubspec.yaml').readAsStringSync());

    expect(
      families,
      contains(_family),
      reason: 'pubspec.yaml fonts: declares $families, not $_family',
    );
  });

  test('AC-4: the countdown font family string is in one lib/ file', () {
    final quoted = RegExp('[\'"]$_family[\'"]');
    final definers = SourceFile.allUnder('lib')
        .where((file) => quoted.hasMatch(file.source))
        .map((file) => file.libPath);

    expect(definers, ['ui/theme/app_typography.dart']);
  });

  test('E-5: a missing or mismatched fonts: section reads as no match', () {
    const mismatched = 'flutter:\n  fonts:\n    - family: Other\n';

    expect(fontFamiliesIn(mismatched), ['Other']);
    expect(fontFamiliesIn(mismatched), isNot(contains(_family)));
    expect(fontFamiliesIn('flutter:\n  uses-material-design: true\n'), isEmpty);
    expect(fontFamiliesIn(''), isEmpty);
  });
}
