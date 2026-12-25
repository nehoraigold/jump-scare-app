import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _aboutSource = File('lib/ui/screens/about_screen.dart')
    .readAsStringSync();

void main() {
  test('AC-8: the About screen hard-codes no color, font or number', () {
    expect(_aboutSource, isNot(contains('Color(')));
    expect(_aboutSource, isNot(contains('Colors.')));
    expect(_aboutSource, isNot(contains('fontFamily')));
    expect(_aboutSource, isNot(matches(RegExp(r'\b\d'))));
  });

  test('AC-8: the screenTop spacing role is gone', () {
    final spacing = File('lib/ui/theme/app_spacing.dart').readAsStringSync();

    expect(spacing, isNot(contains('screenTop')));
    expect(_aboutSource, isNot(contains('screenTop')));
  });
}
