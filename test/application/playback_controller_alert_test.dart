import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

void main() {
  test('AC-12: a jump scare fires exactly once when reached', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(5)]));

    rig.playThrough([seconds(4), seconds(5)]);
    expect(rig.warnedTimes, [seconds(5)]);

    rig.clock.tickAt(seconds(6));
    expect(rig.warnedTimes, [seconds(5)]);
  });

  test('AC-13: no alert while paused; fires once after resuming', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(5)]))
      ..playThrough([seconds(3)])
      ..controller.pause();

    rig.clock
      ..emitTick()
      ..emitTick();
    expect(rig.alert.warned, isEmpty);

    rig.playThrough([seconds(4), seconds(5)]);
    expect(rig.warnedTimes, [seconds(5)]);
  });

  test('AC-14: pausing on a fired scare does not fire it again', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(5)]))
      ..playThrough([seconds(5)])
      ..controller.pause();

    rig.playThrough([seconds(5), seconds(6)]);

    expect(rig.warnedTimes, [seconds(5)]);
  });

  // #69 limits this to DueJumpScare.lateLimit: a warning further past the
  // scare is a false cue (playback_controller_sleep_test.dart, AC-7).
  test('AC-15: a late tick within lateLimit of a scare still fires it', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(5)]));

    rig.playThrough([seconds(3), seconds(6)]);

    expect(rig.warnedTimes, [seconds(5)]);
  });

  test('AC-16: two scares crossed in one tick produce one alert', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(5), seconds(6)]));

    rig.playThrough([seconds(4), seconds(7)]);

    expect(rig.alert.warned, hasLength(1));
  });

  test('AC-17: a scare at 0:00:00 fires on the first tick', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [Duration.zero]));

    rig.playThrough([Duration.zero]);

    expect(rig.warnedTimes, [Duration.zero]);
  });

  test('AC-18: after the last scare nothing is next and nothing fires', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(2), seconds(5)]))
      ..playThrough([seconds(2)]);
    expect(rig.controller.nextJumpScare?.time, seconds(5));

    rig.clock.tickAt(seconds(5));
    expect(rig.controller.nextJumpScare, isNull);

    rig.clock
      ..tickAt(seconds(6))
      ..tickAt(seconds(60));
    expect(rig.warnedTimes, [seconds(2), seconds(5)]);
  });

  test('AC-19: a movie without jump scares plays without alerts', () {
    final rig = PlaybackRig(movieWithScaresAt('Quiet', []));

    rig.playThrough([seconds(1), seconds(2), seconds(90)]);

    expect(rig.alert.warned, isEmpty);
    expect(rig.controller.nextJumpScare, isNull);
  });
}
