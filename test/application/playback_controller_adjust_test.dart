import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

/// The movie "ends" at its last scare, 0:20:00.
final _movie = movieWithScaresAt('A', [
  const Duration(minutes: 12, seconds: 10),
  const Duration(minutes: 12, seconds: 30),
  const Duration(minutes: 20),
]);

const _at120500 = Duration(minutes: 12, seconds: 5, milliseconds: 400);

PlaybackRig _playingAt(Duration elapsed) =>
    PlaybackRig(_movie)..playThrough([elapsed]);

void main() {
  test('AC-2: +15 s moves elapsed and the next scare at once', () {
    final rig = _playingAt(_at120500);
    final before = rig.notifications;

    rig.controller.adjustBy(seconds(15));

    expect(rig.controller.elapsed, const Duration(minutes: 12, seconds: 20));
    expect(rig.notifications, before + 1);
    expect(
      rig.controller.nextJumpScare?.time,
      const Duration(minutes: 12, seconds: 30),
    );
  });

  test('AC-4: adjusting keeps play or pause as it was', () {
    final rig = _playingAt(seconds(100));

    rig.controller.adjustBy(seconds(30));
    expect(rig.controller.isPlaying, isTrue);

    rig.controller
      ..pause()
      ..adjustBy(seconds(-15));
    expect(rig.controller.isPlaying, isFalse);
    expect(rig.controller.elapsed, seconds(115));

    rig.controller.start();
    rig.clock.tickAt(seconds(116));
    expect(rig.controller.elapsed, seconds(116));
  });

  test('AC-5: back from 0:10 clamps to 0:00', () {
    final rig = _playingAt(seconds(10));

    rig.controller.adjustBy(seconds(-30));

    expect(rig.controller.elapsed, Duration.zero);
    expect(rig.clock.elapsed, Duration.zero);
  });

  test('AC-5: at 0:00 back does nothing: no seek, no notify', () {
    final rig = PlaybackRig(_movie)..controller.start();
    final before = rig.notifications;

    rig.controller.adjustBy(seconds(-15));

    expect(rig.clock.elapsed, Duration.zero);
    expect(rig.notifications, before);
  });

  test('AC-5: near the end +30 s lands exactly on the end', () {
    final rig = _playingAt(const Duration(minutes: 19, seconds: 50));

    rig.controller.adjustBy(seconds(30));

    expect(rig.clock.elapsed, const Duration(minutes: 20));
    expect(rig.controller.canMoveForward, isFalse);
  });

  test('AC-5: past the end forward does nothing and back is allowed', () {
    final rig = _playingAt(const Duration(minutes: 21));
    final before = rig.notifications;

    rig.controller.adjustBy(seconds(15));
    expect(rig.clock.elapsed, const Duration(minutes: 21));
    expect(rig.notifications, before);

    expect(rig.controller.canMoveBack, isTrue);
    rig.controller.adjustBy(seconds(-15));
    expect(rig.clock.elapsed, const Duration(minutes: 20));
  });

  test('E-2: before start nothing can move', () {
    final rig = PlaybackRig(_movie);

    rig.controller.adjustBy(seconds(15));

    expect(rig.controller.canMoveBack, isFalse);
    expect(rig.controller.canMoveForward, isFalse);
    expect(rig.clock.elapsed, Duration.zero);
    expect(rig.notifications, 0);
  });

  test('E-2: switching movies resets the range with the schedule', () {
    final rig = PlaybackRig(movieWithScaresAt('Short', [seconds(5)]))
      ..playThrough([seconds(5)]);
    expect(rig.controller.canMoveForward, isFalse);

    rig.selection.value = _movie;
    rig.playThrough([seconds(5)]);

    expect(rig.controller.canMoveForward, isTrue);
  });

  test('E-3: can-move uses whole shown seconds; the phase survives', () {
    final rig = _playingAt(const Duration(milliseconds: 700));
    expect(rig.controller.canMoveBack, isFalse);

    rig.clock.tickAt(_at120500);
    rig.controller.adjustBy(seconds(15));

    expect(
      rig.clock.elapsed,
      const Duration(minutes: 12, seconds: 20, milliseconds: 400),
    );
  });
}
