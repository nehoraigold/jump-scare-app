import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

final _movieA = movieWithScaresAt('A', [seconds(5)]);
final _movieB = movieWithScaresAt('B', [seconds(3), seconds(9)]);

PlaybackRig _rigPlayingAAtSeven() =>
    PlaybackRig(_movieA)..playThrough([seconds(5), seconds(7)]);

void main() {
  test('AC-22: selecting a different movie resets playback', () {
    final rig = _rigPlayingAAtSeven();
    final resetsBefore = rig.clock.resetCount;

    rig.selection.value = _movieB;

    expect(rig.clock.resetCount, resetsBefore + 1);
    expect(rig.controller.elapsed, Duration.zero);
    expect(rig.controller.hasStarted, isFalse);
    expect(rig.controller.isPlaying, isFalse);
    expect(rig.controller.nextJumpScare, same(_movieB.jumpScares.first));
  });

  test('AC-23: the new movie fires its scares, the old one no longer does', () {
    final rig = _rigPlayingAAtSeven()..selection.value = _movieB;

    rig.playThrough([seconds(3), seconds(5), seconds(9)]);

    expect(rig.alert.warned, [
      _movieA.jumpScares.first,
      _movieB.jumpScares[0],
      _movieB.jumpScares[1],
    ]);
  });

  test('AC-24: going Back keeps playing; re-selecting resumes', () {
    final rig = PlaybackRig(_movieA)..playThrough([seconds(2)]);
    final resetsBefore = rig.clock.resetCount;

    rig.selection.value = null;
    expect(rig.clock.resetCount, resetsBefore);
    expect(rig.controller.elapsed, seconds(2));
    expect(rig.controller.isPlaying, isTrue);

    rig.clock.tickAt(seconds(5));
    expect(rig.warnedTimes, [seconds(5)]);

    rig.selection.value = _movieA;
    expect(rig.clock.resetCount, resetsBefore);
    expect(rig.controller.elapsed, seconds(5));
    expect(rig.controller.hasStarted, isTrue);
  });
}
