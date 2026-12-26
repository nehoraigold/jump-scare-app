import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/jump_scare_notification.dart';
import 'package:scaredy_cat/data/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/local_notification_permissions.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes/fake_notification_platform.dart';

LocalNotificationBackgroundWarnings _warnings() {
  final plugin = FlutterLocalNotificationsPlugin();
  return LocalNotificationBackgroundWarnings(
    plugin: plugin,
    permissions: LocalNotificationPermissions(plugin),
  );
}

List<FlutterErrorDetails> _recordReportedErrors() {
  final reported = <FlutterErrorDetails>[];
  final originalOnError = FlutterError.onError;
  FlutterError.onError = reported.add;
  addTearDown(() => FlutterError.onError = originalOnError);
  return reported;
}

String _utcSeconds(DateTime time) =>
    time.toUtc().toIso8601String().split('.').first;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeNotificationPlatform platform;

  setUp(
    () => platform = FakeNotificationPlatform.start(TargetPlatform.android),
  );

  group('AC-17: scheduleAt', () {
    test('replaces pending warnings with one per time, in UTC', () async {
      final first = DateTime.now().add(const Duration(minutes: 5));
      final second = first.add(const Duration(minutes: 1));
      _warnings().scheduleAt([first, second]);
      await pumpEventQueue();

      expect(platform.methods, [
        'initialize',
        'cancelAll',
        'zonedSchedule',
        'zonedSchedule',
      ]);
      final scheduled = platform.callsTo('zonedSchedule').toList();
      for (final (id, time) in [first, second].indexed) {
        final arguments = scheduled[id].arguments as Map<Object?, Object?>;
        expect(arguments['id'], id);
        expect(arguments['timeZoneName'], tz.UTC.name);
        expect(arguments['scheduledDateTime'], _utcSeconds(time));
      }
    });

    test('uses exact alarms and the generic notification', () async {
      _warnings().scheduleAt([DateTime.now().add(const Duration(hours: 1))]);
      await pumpEventQueue();

      final arguments =
          platform.callsTo('zonedSchedule').single.arguments
              as Map<Object?, Object?>;
      expect(arguments['title'], JumpScareNotification.title);
      expect(arguments['body'], isNull);
      final specifics = arguments['platformSpecifics'] as Map<Object?, Object?>;
      expect(specifics['scheduleMode'], 'exactAllowWhileIdle');
      expect(specifics['channelId'], JumpScareNotification.channelId);
    });

    test('skips a time too close to fire on time', () async {
      _warnings().scheduleAt([DateTime.now()]);
      await pumpEventQueue();

      expect(platform.callsTo('zonedSchedule'), isEmpty);
    });

    test('calls take effect in the order they were made', () async {
      final warnings = _warnings()
        ..scheduleAt([DateTime.now().add(const Duration(hours: 1))])
        ..cancelAll();
      await warnings.check();

      expect(platform.methods, [
        'initialize',
        'cancelAll',
        'zonedSchedule',
        'cancelAll',
        'areNotificationsEnabled',
      ]);
    });

    test('initializes once and asks for no permission', () async {
      final warnings = _warnings()
        ..cancelAll()
        ..cancelAll();
      await warnings.check();

      expect(platform.callsTo('initialize'), hasLength(1));
      expect(
        platform.methods,
        isNot(contains('requestNotificationsPermission')),
      );
      expect(platform.methods, isNot(contains('requestExactAlarmsPermission')));
    });
  });

  group('AC-18: a failure never throws and turns warnings off', () {
    for (final method in [
      'initialize',
      'cancelAll',
      'zonedSchedule',
      'areNotificationsEnabled',
      'requestNotificationsPermission',
    ]) {
      test('when $method fails', () async {
        final reported = _recordReportedErrors();
        platform
          ..grantAll(granted: true)
          ..failing.add(method);
        final warnings = _warnings()
          ..scheduleAt([DateTime.now().add(const Duration(hours: 1))]);
        await warnings.request();

        expect(reported, hasLength(1));
        expect(reported.single.library, 'background warnings');
        expect(await warnings.check(), BackgroundWarningAccess.denied);

        final callsAfterFailure = platform.calls.length;
        warnings.scheduleAt([DateTime.now().add(const Duration(hours: 2))]);
        await pumpEventQueue();
        expect(platform.calls, hasLength(callsAfterFailure));
      });
    }

    test('when the plugin fails with a non-platform error', () async {
      final reported = _recordReportedErrors();
      // A malformed answer makes the plugin throw a TypeError, not a
      // PlatformException.
      platform.results['areNotificationsEnabled'] = 'not a bool';
      final warnings = _warnings();

      expect(await warnings.check(), BackgroundWarningAccess.denied);
      expect(reported, hasLength(1));
      expect(reported.single.exception, isNot(isA<PlatformException>()));

      final callsAfterFailure = platform.calls.length;
      warnings
        ..scheduleAt([DateTime.now().add(const Duration(hours: 1))])
        ..cancelAll();
      expect(await warnings.request(), BackgroundWarningAccess.denied);
      expect(await warnings.check(), BackgroundWarningAccess.denied);
      expect(platform.calls, hasLength(callsAfterFailure));
      expect(reported, hasLength(1));
    });
  });
}
