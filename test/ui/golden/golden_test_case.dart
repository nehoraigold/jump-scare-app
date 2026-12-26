import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'golden_host.dart';
import 'golden_surface.dart';
import 'precache_logos.dart';

/// The only place golden tests are declared (why: #24).
///
/// Renders on a fixed [surface], drives the UI to its state with [pumpState],
/// and compares [subject] (the whole app by default) with [goldenFile],
/// relative to `test/ui/golden/`. Skipped where [rendersGoldens] is false.
void testGolden(
  String description, {
  required String goldenFile,
  required Future<void> Function(WidgetTester tester) pumpState,
  Size surface = goldenSurface,
  Finder? subject,
}) {
  testWidgets(description, skip: !rendersGoldens(Platform.operatingSystem), (
    tester,
  ) async {
    useGoldenSurface(tester, surface: surface);
    _hideDebugBanner();
    await precacheLogos(tester);
    await pumpState(tester);
    await expectLater(
      subject ?? find.byType(MaterialApp),
      matchesGoldenFile(goldenFile),
    );
  });
}

/// The real app shows the banner in debug builds, but release users never
/// see it, so it has no place in a baseline.
void _hideDebugBanner() {
  WidgetsApp.debugAllowBannerOverride = false;
  addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
}
