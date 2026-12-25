import 'package:flutter_test/flutter_test.dart';

import 'golden_host.dart';

void main() {
  test('AC-12: goldens render like CI only on Linux', () {
    expect(rendersGoldens('linux'), isTrue);
  });

  for (final os in ['macos', 'windows', 'android', 'ios', 'fuchsia', '']) {
    test('AC-12: goldens are skipped on "$os"', () {
      expect(rendersGoldens(os), isFalse);
    });
  }
}
