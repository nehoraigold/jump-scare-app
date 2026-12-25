import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/utils/utils.dart';

void main() {
  group('durationToString', () {
    test('formats as h:mm:ss without microseconds', () {
      expect(
        durationToString(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });
  });
}
