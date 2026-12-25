import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/playback_status.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

const _tenMinutes = Duration(minutes: 10);

void main() {
  test('AC-13: a movie with no scares finishes at its runtime', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [], runtime: _tenMinutes))
      ..playThrough([_tenMinutes - seconds(1)]);
    expect(rig.controller.status, PlaybackStatus.playing);

    rig.clock.tickAt(_tenMinutes);

    expect(rig.controller.status, PlaybackStatus.finished);
  });

  test('AC-13: a movie with no runtime never finishes', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [seconds(5)]))
      ..playThrough([seconds(5), const Duration(hours: 10)]);

    expect(rig.controller.status, PlaybackStatus.playing);
  });

  test('AC-14: a scare at the runtime alerts once, before finishing', () {
    final rig = PlaybackRig(
      movieWithScaresAt('A', [_tenMinutes], runtime: _tenMinutes),
    );
    PlaybackStatus? statusWhenWarned;
    rig.alert.onWarn = (_) => statusWhenWarned = rig.controller.status;

    rig.playThrough([_tenMinutes, _tenMinutes]);

    expect(rig.warnedTimes, [_tenMinutes]);
    expect(statusWhenWarned, PlaybackStatus.playing);
    expect(rig.controller.status, PlaybackStatus.finished);
  });

  test('AC-15: a jump past a scare and the runtime alerts, then finishes', () {
    final rig = PlaybackRig(
      movieWithScaresAt('A', [seconds(30)], runtime: seconds(60)),
    )..playThrough([seconds(10), seconds(90)]);

    expect(rig.warnedTimes, [seconds(30)]);
    expect(rig.controller.status, PlaybackStatus.finished);

    rig.clock
      ..tickAt(seconds(120))
      ..emitTick();
    expect(rig.warnedTimes, [seconds(30)]);
  });

  test('AC-16: finishing notifies listeners once', () {
    final rig = PlaybackRig(movieWithScaresAt('A', [], runtime: seconds(2)))
      ..playThrough([seconds(1)]);
    final notifications = rig.notifications;

    rig.clock.tickAt(seconds(2));

    expect(rig.notifications, notifications + 1);
  });

  test('a finished movie cannot be moved back', () {
    final rig = PlaybackRig(
      movieWithScaresAt('A', [seconds(30)], runtime: seconds(60)),
    )..playThrough([seconds(60)]);
    expect(rig.controller.status, PlaybackStatus.finished);

    rig.controller.adjustBy(-seconds(30));

    expect(rig.controller.canMoveBack, isFalse);
    expect(rig.controller.canMoveForward, isFalse);
    expect(rig.controller.status, PlaybackStatus.finished);
    expect(rig.controller.elapsed, seconds(60));
  });
}
