import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

final _movie = movieWithScaresAt('A', [seconds(5)]);

void main() {
  test('AC-10: start runs the clock and marks playback as started', () {
    final rig = PlaybackRig(_movie);

    rig.controller.start();

    expect(rig.clock.isRunning, isTrue);
    expect(rig.controller.isPlaying, isTrue);
    expect(rig.controller.hasStarted, isTrue);
    expect(rig.notifications, 1);
  });

  test('AC-11: pause stops playback but keeps progress; toggle alternates', () {
    final rig = PlaybackRig(_movie)..playThrough([seconds(3)]);

    rig.controller.pause();

    expect(rig.controller.isPlaying, isFalse);
    expect(rig.controller.hasStarted, isTrue);
    expect(rig.controller.elapsed, seconds(3));

    rig.controller.toggle();
    expect(rig.controller.isPlaying, isTrue);
    rig.controller.toggle();
    expect(rig.controller.isPlaying, isFalse);
    expect(rig.controller.elapsed, seconds(3));
  });

  test('AC-20: elapsed is whole seconds and notifies only when it changes', () {
    final rig = PlaybackRig(_movie)..controller.start();
    rig.clock.tickAt(const Duration(milliseconds: 4900));
    expect(rig.controller.elapsed, seconds(4));

    final before = rig.notifications;
    rig.clock.tickAt(const Duration(milliseconds: 4950));
    expect(rig.notifications, before, reason: 'same second, no alert');

    rig.clock.tickAt(const Duration(milliseconds: 5100));
    expect(rig.notifications, before + 1, reason: 'alert and new second');

    rig.clock.tickAt(const Duration(milliseconds: 6000));
    expect(rig.notifications, before + 2, reason: 'new second');
  });

  test('AC-21: start without a selected movie does nothing', () {
    final rig = PlaybackRig();

    rig.controller.start();

    expect(rig.clock.isRunning, isFalse);
    expect(rig.controller.hasStarted, isFalse);
    expect(rig.notifications, 0);
  });

  test('AC-25: rapid input keeps state consistent and alerts once', () {
    final other = movieWithScaresAt('B', [seconds(5)]);
    final rig = PlaybackRig(_movie);
    for (var i = 0; i < 7; i++) {
      rig.controller
        ..start()
        ..pause()
        ..toggle();
      expect(rig.controller.isPlaying, rig.clock.isRunning);
    }
    rig.selection
      ..value = other
      ..value = _movie
      ..value = other;
    rig.playThrough([seconds(5), seconds(5), seconds(6)]);
    rig.controller
      ..toggle()
      ..toggle();
    rig.clock.tickAt(seconds(7));

    expect(rig.controller.isPlaying, rig.clock.isRunning);
    expect(rig.warnedTimes, [seconds(5)]);
  });

  test('AC-26: dispose releases the clock and ignores later events', () {
    final rig = PlaybackRig(_movie)..controller.start();

    rig.controller.dispose();
    rig.clock.tickAt(seconds(5));
    rig.selection.value = movieWithScaresAt('B', [seconds(1)]);

    expect(rig.clock.isDisposed, isTrue);
    expect(rig.alert.warned, isEmpty);
    expect(rig.notifications, 1);
  });
}
