import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

void main() {
  test('AC-6: scares skipped forward past never alert; the next one does', () {
    final rig = PlaybackRig(
      movieWithScaresAt('A', [seconds(20), seconds(30), seconds(50)]),
    )..playThrough([seconds(10)]);

    rig.controller.adjustBy(seconds(30));
    rig.clock
      ..emitTick()
      ..tickAt(seconds(45));
    expect(rig.alert.warned, isEmpty);

    rig.clock
      ..tickAt(seconds(50))
      ..tickAt(seconds(51));
    expect(rig.warnedTimes, [seconds(50)]);
  });

  test('AC-7: moving back before an alerted scare alerts it once again', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(20), seconds(60)]))
      ..playThrough([seconds(20), seconds(25)]);
    expect(rig.warnedTimes, [seconds(20)]);

    rig.controller.adjustBy(seconds(-15));
    expect(rig.controller.elapsed, seconds(10));

    rig.clock
      ..tickAt(seconds(15))
      ..tickAt(seconds(20))
      ..tickAt(seconds(21))
      ..tickAt(seconds(22));
    expect(rig.warnedTimes, [seconds(20), seconds(20)]);
  });

  test('AC-8: landing on a scare does not alert; one 1 s later does', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(25), seconds(26)]))
      ..playThrough([seconds(10)]);

    rig.controller.adjustBy(seconds(15));
    rig.clock.emitTick();
    expect(rig.alert.warned, isEmpty);

    rig.clock
      ..tickAt(seconds(26))
      ..tickAt(seconds(27));
    expect(rig.warnedTimes, [seconds(26)]);
  });

  test('AC-8: a tick right after a forward seek fires nothing skipped', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(12), seconds(90)]))
      ..playThrough([seconds(10)]);

    rig.controller.adjustBy(seconds(30));
    rig.clock.emitTick();

    expect(rig.alert.warned, isEmpty);
  });

  test('E-4: rapid taps stack, clamp, and alert once per direction', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(60), seconds(100)]))
      ..playThrough([seconds(1)]);
    for (var i = 0; i < 10; i++) {
      rig.controller.adjustBy(seconds(15));
    }
    expect(rig.clock.elapsed, seconds(100));

    rig.controller.adjustBy(seconds(-30));
    final before = rig.notifications;
    for (var i = 0; i < 4; i++) {
      rig.controller
        ..adjustBy(seconds(15))
        ..adjustBy(seconds(-15));
    }
    expect(rig.clock.elapsed, seconds(70));
    expect(rig.notifications, before + 8);

    rig.clock
      ..tickAt(seconds(100))
      ..tickAt(seconds(101));
    expect(rig.warnedTimes, [seconds(100)]);
  });

  test('E-5: a scare at 0:00 does not alert again after moving back', () {
    final rig = PlaybackRig(
      movieWithScaresAt('A', [Duration.zero, seconds(90)]),
    )..playThrough([seconds(1), seconds(10)]);
    expect(rig.warnedTimes, [Duration.zero]);

    rig.controller.adjustBy(seconds(-30));
    rig.clock.tickAt(seconds(1));

    expect(rig.warnedTimes, [Duration.zero]);
  });

  test('E-6: +30 s that clamps onto a scare at the end does not alert', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(60)]))
      ..playThrough([seconds(45)]);

    rig.controller.adjustBy(seconds(30));
    rig.clock.tickAt(seconds(61));

    expect(rig.clock.elapsed, seconds(61));
    expect(rig.alert.warned, isEmpty);
  });
}
