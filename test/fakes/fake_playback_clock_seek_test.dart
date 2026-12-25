import 'package:flutter_test/flutter_test.dart';

import 'fake_playback_clock.dart';
import 'scare_at.dart';

void main() {
  test('E-7: the fake seekTo follows the real clock contract', () {
    final clock = FakePlaybackClock();
    final ticks = <Duration>[];
    clock.ticks.listen(ticks.add);

    clock.seekTo(seconds(40));
    expect(clock.elapsed, seconds(40));
    expect(clock.isRunning, isFalse);

    clock
      ..start()
      ..seekTo(seconds(10));
    expect(clock.elapsed, seconds(10));
    expect(clock.isRunning, isTrue);
    expect(ticks, isEmpty);

    expect(
      () => clock.seekTo(const Duration(microseconds: -1)),
      throwsArgumentError,
    );
    clock.reset();
    expect(clock.elapsed, Duration.zero);
  });
}
