import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';

import 'playback_panel_harness.dart';

const _phone = 390.0;
const _wide = 800.0;

/// [AppSizes.timerPanelMaxWidth] plus the 20 px screen padding on each side.
const _fullPanelBoundary = 340.0;

/// The default test font is much wider than E1234, so these tests load the
/// real font to measure the countdown as a viewer would see it.
Future<void> _loadCountdownFont() async {
  final bytes = File('fonts/E1234.ttf').readAsBytesSync();
  final loader = FontLoader(AppTypography.countdownFontFamily)
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

double _panelWidth(WidgetTester tester) =>
    tester.getSize(PlaybackPanelHarness.panel).width;

void main() {
  setUpAll(_loadCountdownFont);

  testWidgets('AC-5: on a 390 px phone the panel is 300 and unscaled', (
    tester,
  ) async {
    await PlaybackPanelHarness().pump(tester, width: _phone);

    expect(tester.takeException(), isNull);
    expect(_panelWidth(tester), AppSizes.timerPanelMaxWidth);
    expect(PlaybackPanelHarness.isUnscaled(tester, '0:00:00'), isTrue);
  });

  testWidgets('AC-6: on an 800 px screen the panel is 300 and centred', (
    tester,
  ) async {
    await PlaybackPanelHarness().pump(tester, width: _wide);

    final panel = tester.getRect(PlaybackPanelHarness.panel);
    expect(tester.takeException(), isNull);
    expect(panel.width, AppSizes.timerPanelMaxWidth);
    expect(panel.center.dx, _wide / 2);
  });

  testWidgets('E-5: resizing 390 → 200 → 390 px follows the available width', (
    tester,
  ) async {
    final harness = PlaybackPanelHarness();

    const steps = [(_phone, 300.0), (200.0, 160.0), (_phone, 300.0)];

    for (final (width, expected) in steps) {
      await harness.pump(tester, width: width);
      expect(tester.takeException(), isNull, reason: 'at $width px');
      expect(_panelWidth(tester), expected, reason: 'at $width px');
    }
  });

  testWidgets('E-6: the panel is 300 at 340 px and narrower at 339 px', (
    tester,
  ) async {
    final harness = PlaybackPanelHarness();

    await harness.pump(tester, width: _fullPanelBoundary);
    expect(tester.takeException(), isNull);
    expect(_panelWidth(tester), AppSizes.timerPanelMaxWidth);

    await harness.pump(tester, width: _fullPanelBoundary - 1);
    expect(tester.takeException(), isNull);
    expect(_panelWidth(tester), lessThan(AppSizes.timerPanelMaxWidth));
  });
}
