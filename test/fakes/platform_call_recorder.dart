import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records every call the app sends on [SystemChannels.platform], where
/// Flutter sends both system sounds and haptics.
class PlatformCallRecorder {
  PlatformCallRecorder._();

  /// Starts recording for the rest of the current test.
  factory PlatformCallRecorder.start(WidgetTester tester) {
    final recorder = PlatformCallRecorder._();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => recorder._calls.add(call),
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    return recorder;
  }

  static const _sound = 'SystemSound.play';
  static const _haptic = 'HapticFeedback.vibrate';

  final _calls = <MethodCall>[];

  /// Clicks, the only system sound Flutter plays on a tap.
  int get sounds => _calls.where((call) => call.method == _sound).length;

  /// The plain vibration that jump scare alerts use.
  int get plainVibrations => _haptics.where((h) => h == null).length;

  /// Every haptic, as its `HapticFeedbackType` name or null when plain.
  List<Object?> get haptics => _haptics.toList();

  Iterable<Object?> get _haptics => _calls
      .where((call) => call.method == _haptic)
      .map((call) => call.arguments);
}
