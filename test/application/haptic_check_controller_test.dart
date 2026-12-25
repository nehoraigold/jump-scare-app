import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/haptic_check_controller.dart';
import 'package:jump_scare_app/application/haptic_check_status.dart';

import '../fakes/recording_haptic_device.dart';

const _almostCooldown = Duration(milliseconds: 999);
const _restOfCooldown = Duration(milliseconds: 1);

/// A controller over [device] that counts its notifications.
class _Rig {
  _Rig({bool isUnavailable = false})
    : device = RecordingHapticDevice(isUnavailable: isUnavailable) {
    controller = HapticCheckController(device)
      ..addListener(() => notifications++);
  }

  final RecordingHapticDevice device;
  late final HapticCheckController controller;
  int notifications = 0;
}

void main() {
  test('HC-1: starts notTested when the device may vibrate', () {
    expect(_Rig().controller.status, HapticCheckStatus.notTested);
  });

  test('HC-1: starts unavailable when the device cannot vibrate', () {
    final rig = _Rig(isUnavailable: true);

    expect(rig.controller.status, HapticCheckStatus.unavailable);
  });

  test('HC-2: a test vibrates once, moves to sent and starts the cooldown', () {
    fakeAsync((async) {
      final rig = _Rig();

      rig.controller.testVibration();

      expect(rig.device.vibrations, 1);
      expect(rig.controller.status, HapticCheckStatus.sent);
      expect(rig.controller.canTest, isFalse);
      expect(rig.notifications, 1);
    });
  });

  test('HC-3: testing is allowed again exactly when the cooldown ends', () {
    fakeAsync((async) {
      final rig = _Rig();
      rig.controller.testVibration();

      async.elapse(_almostCooldown);
      expect(rig.controller.canTest, isFalse);

      async.elapse(_restOfCooldown);
      expect(rig.controller.canTest, isTrue);
      expect(rig.notifications, 2);
    });
  });

  test('HC-4: three taps in the same instant vibrate once', () {
    fakeAsync((async) {
      final rig = _Rig();

      for (var tap = 0; tap < 3; tap++) {
        rig.controller.testVibration();
      }

      expect(rig.device.vibrations, 1);
    });
  });

  test('HC-5: from sent, confirmFelt gives felt', () {
    fakeAsync((async) {
      final controller = _Rig().controller..testVibration();

      controller.confirmFelt();

      expect(controller.status, HapticCheckStatus.felt);
    });
  });

  test('HC-5: from sent, reportNotFelt gives notFelt', () {
    fakeAsync((async) {
      final controller = _Rig().controller..testVibration();

      controller.reportNotFelt();

      expect(controller.status, HapticCheckStatus.notFelt);
    });
  });

  group('HC-6: answers outside sent are ignored', () {
    final arrange = <HapticCheckStatus, void Function(HapticCheckController)>{
      HapticCheckStatus.notTested: (_) {},
      HapticCheckStatus.felt: (controller) => controller
        ..testVibration()
        ..confirmFelt(),
      HapticCheckStatus.notFelt: (controller) => controller
        ..testVibration()
        ..reportNotFelt(),
    };
    for (final MapEntry(key: status, value: reach) in arrange.entries) {
      test('HC-6: in ${status.name}', () {
        fakeAsync((async) {
          final rig = _Rig();
          reach(rig.controller);
          final notificationsBefore = rig.notifications;

          rig.controller
            ..confirmFelt()
            ..reportNotFelt();

          expect(rig.controller.status, status);
          expect(rig.notifications, notificationsBefore);
        });
      });
    }

    test('HC-6: in unavailable', () {
      final controller = _Rig(isUnavailable: true).controller
        ..confirmFelt()
        ..reportNotFelt();

      expect(controller.status, HapticCheckStatus.unavailable);
    });
  });

  test('HC-7: a test while unavailable still vibrates, status unchanged', () {
    fakeAsync((async) {
      final rig = _Rig(isUnavailable: true);

      rig.controller.testVibration();

      expect(rig.device.vibrations, 1);
      expect(rig.controller.status, HapticCheckStatus.unavailable);
    });
  });

  final answers = <String, void Function(HapticCheckController)>{
    'felt': (controller) => controller.confirmFelt(),
    'notFelt': (controller) => controller.reportNotFelt(),
  };
  for (final MapEntry(key: name, value: answer) in answers.entries) {
    test('HC-8: a new test after $name goes back to sent', () {
      fakeAsync((async) {
        final rig = _Rig();
        rig.controller.testVibration();
        answer(rig.controller);
        async.elapse(HapticCheckController.testCooldown);

        rig.controller.testVibration();

        expect(rig.controller.status, HapticCheckStatus.sent);
        expect(rig.device.vibrations, 2);
      });
    });
  }

  test('HC-9: dispose during the cooldown cancels the timer', () {
    fakeAsync((async) {
      final rig = _Rig();
      rig.controller
        ..testVibration()
        ..dispose();

      expect(
        () => async.elapse(HapticCheckController.testCooldown),
        returnsNormally,
      );
      expect(async.pendingTimers, isEmpty);
      expect(rig.notifications, 1);
    });
  });
}
