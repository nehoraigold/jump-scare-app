import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/jump_scare_notification.dart';

void main() {
  const darwin = JumpScareNotification.darwin;
  const android = JumpScareNotification.android;

  test('AC-1: the iOS warning plays a sound, so it vibrates', () {
    expect(darwin.presentSound, isTrue);
  });

  test('AC-2: the iOS sound is the default one, and nothing else shows', () {
    expect(darwin.sound, isNull);
    expect(darwin.presentAlert, isFalse);
    expect(darwin.presentBanner, isFalse);
    expect(darwin.presentList, isFalse);
    expect(darwin.presentBadge, isFalse);
    expect(darwin.interruptionLevel, InterruptionLevel.active);
  });

  test('AC-3: the Android channel stays silent with vibration', () {
    expect(android.playSound, isFalse);
    expect(android.enableVibration, isTrue);
    expect(android.channelId, 'jump_scare_warnings');
    expect(android.importance, Importance.defaultImportance);
  });

  test('AC-5: only iOS plays a sound', () {
    const details = JumpScareNotification.details;

    expect(details.iOS?.presentSound, isTrue);
    expect(details.android?.playSound, isFalse);
  });
}
