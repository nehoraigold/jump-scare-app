import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/data/haptic_jump_scare_alert.dart';

import '../fakes/scare_at.dart';

const _vibrate = 'HapticFeedback.vibrate';

void _handlePlatformCalls(Future<Object?>? Function(MethodCall) handler) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, handler);
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AC-33: warn vibrates once', () async {
    final calls = <String>[];
    _handlePlatformCalls((call) async {
      calls.add(call.method);
      return null;
    });

    const HapticJumpScareAlert().warn(scareAt(seconds(5)));
    await pumpEventQueue();

    expect(calls, [_vibrate]);
  });

  test('AC-33: a failing platform call is reported, not thrown', () async {
    final reported = <FlutterErrorDetails>[];
    final originalOnError = FlutterError.onError;
    FlutterError.onError = reported.add;
    addTearDown(() => FlutterError.onError = originalOnError);
    _handlePlatformCalls(
      (call) async => throw PlatformException(code: 'unsupported'),
    );

    expect(
      () => const HapticJumpScareAlert().warn(scareAt(seconds(5))),
      returnsNormally,
    );
    await pumpEventQueue();

    expect(reported.single.exception, isA<PlatformException>());
  });
}
