import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

/// The notification plugin's native side on Android or iOS, faked at its
/// method channel: it records every call and answers as the test sets.
class FakeNotificationPlatform {
  FakeNotificationPlatform._();

  /// Pretends to run on [platform] for the rest of the current test.
  factory FakeNotificationPlatform.start(TargetPlatform platform) {
    final fake = FakeNotificationPlatform._();
    debugDefaultTargetPlatformOverride = platform;
    FlutterLocalNotificationsPlatform.instance =
        platform == TargetPlatform.android
        ? AndroidFlutterLocalNotificationsPlugin()
        : IOSFlutterLocalNotificationsPlugin();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_channel, fake._handle);
    addTearDown(() {
      messenger.setMockMethodCallHandler(_channel, null);
      debugDefaultTargetPlatformOverride = null;
    });
    return fake;
  }

  final calls = <MethodCall>[];

  /// What each method returns, by name. Missing ones return null.
  final results = <String, Object?>{'initialize': true};

  /// Methods that fail with a [PlatformException].
  final failing = <String>{};

  List<String> get methods => [for (final call in calls) call.method];

  Iterable<MethodCall> callsTo(String method) =>
      calls.where((call) => call.method == method);

  /// Grants or refuses everything [LocalNotificationPermissions] reads.
  void grantAll({required bool granted}) => results.addAll({
    'areNotificationsEnabled': granted,
    'canScheduleExactNotifications': granted,
    'requestNotificationsPermission': granted,
    'checkPermissions': {'isEnabled': granted},
    'requestPermissions': granted,
  });

  Future<Object?> _handle(MethodCall call) async {
    calls.add(call);
    if (failing.contains(call.method)) {
      throw PlatformException(code: 'failed', message: call.method);
    }
    return results[call.method];
  }
}
