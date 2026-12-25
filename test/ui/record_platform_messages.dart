import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what the app asks screen readers to announce.
List<String> recordAnnouncements(WidgetTester tester) {
  final announced = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final event = message! as Map<Object?, Object?>;
      final data = event['data']! as Map<Object?, Object?>;
      if (event['type'] == 'announce') {
        announced.add(data['message']! as String);
      }
      return null;
    },
  );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return announced;
}

/// Records the names of the platform calls the app makes, such as
/// `SystemSound.play` or `HapticFeedback.vibrate`.
List<String> recordPlatformCalls(WidgetTester tester) {
  final calls = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async => calls.add(call.method),
  );
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return calls;
}
