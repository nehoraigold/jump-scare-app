import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/utils/utils.dart';

void main() {
  group('stringToDuration', () {
    test('parses hours, minutes and seconds', () {
      expect(
        stringToDuration('1:02:03'),
        const Duration(hours: 1, minutes: 2, seconds: 3),
      );
    });

    test('parses a zero timestamp', () {
      expect(stringToDuration('0:00:00'), Duration.zero);
    });

    test('throws FormatException on a malformed timestamp', () {
      expect(() => stringToDuration('1:xx:03'), throwsFormatException);
    });
  });

  group('durationToString', () {
    test('formats as h:mm:ss without microseconds', () {
      expect(
        durationToString(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });

    test('round-trips through stringToDuration', () {
      const duration = Duration(minutes: 42, seconds: 7);
      expect(stringToDuration(durationToString(duration)), duration);
    });
  });
}
