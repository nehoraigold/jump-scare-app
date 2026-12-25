import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'contrast_ratio.dart';

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);
const _grey = Color(0xFF777777);

void main() {
  test('AC-6: black on white is 21:1', () {
    expect(contrastRatio(_black, _white), closeTo(21, 0.001));
  });

  test('AC-6: a color against itself is 1:1', () {
    expect(contrastRatio(_grey, _grey), closeTo(1, 0.001));
  });

  test('AC-6: argument order does not matter', () {
    expect(contrastRatio(_white, _grey), contrastRatio(_grey, _white));
  });

  test('AC-6: mid grey on white matches the published WCAG value', () {
    // #777777 on white is the well-known 4.48:1 just-fail case.
    expect(contrastRatio(_grey, _white), closeTo(4.48, 0.01));
  });
}
