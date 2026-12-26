import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/app/background_warnings_factory.dart';
import 'package:scaredy_cat/data/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/no_background_warnings.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';

void main() {
  group('AC-20: BackgroundWarningsFactory', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      test('$platform phones get notifications', () {
        final ports = BackgroundWarningsFactory.create(
          platform: platform,
          isWeb: false,
        );

        expect(ports.permission, isA<LocalNotificationBackgroundWarnings>());
        expect(ports.scheduler, same(ports.permission));
      });
    }

    for (final platform in TargetPlatform.values) {
      test('$platform on the web gets none', () {
        final ports = BackgroundWarningsFactory.create(
          platform: platform,
          isWeb: true,
        );

        expect(ports.permission, isA<NoBackgroundWarnings>());
        expect(ports.scheduler, isA<NoBackgroundWarnings>());
      });
    }

    for (final platform in [
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.fuchsia,
    ]) {
      test('$platform gets none', () {
        final ports = BackgroundWarningsFactory.create(
          platform: platform,
          isWeb: false,
        );

        expect(ports.permission, isA<NoBackgroundWarnings>());
      });
    }
  });

  test('AC-20: NoBackgroundWarnings is unsupported and does nothing', () async {
    const none = NoBackgroundWarnings();

    expect(await none.check(), BackgroundWarningAccess.unsupported);
    expect(await none.request(), BackgroundWarningAccess.unsupported);
    expect(() => none.scheduleAt([DateTime.now()]), returnsNormally);
    expect(none.cancelAll, returnsNormally);
  });
}
