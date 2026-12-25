import 'package:flutter_test/flutter_test.dart';

/// Scales text down for every test in the calling file.
///
/// The test font is wider than E1234 and the timer card is a fixed 300px, so
/// the playback card would overflow at full size.
void useSmallTestText() {
  setUp(() {
    TestWidgetsFlutterBinding
            .instance
            .platformDispatcher
            .textScaleFactorTestValue =
        0.5;
  });
  tearDown(
    () => TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearTextScaleFactorTestValue(),
  );
}
