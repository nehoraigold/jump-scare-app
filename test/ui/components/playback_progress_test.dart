import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_progress.dart';
import 'package:material_ui/material_ui.dart';

import '../material_app_harness.dart';
import 'component_harness.dart';

const _elapsed = Duration(hours: 1, minutes: 2, seconds: 3);

Future<void> _pumpProgress(WidgetTester tester, {double textScale = 1}) =>
    pumpComponent(
      tester,
      const PlaybackProgress(progress: 0.3, elapsed: _elapsed),
      textScale: textScale,
    );

void main() {
  testWidgets('AC-22: the bar shows the progress and the row the time', (
    tester,
  ) async {
    await _pumpProgress(tester);

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    final scheme = appTheme(tester, find.byType(PlaybackProgress)).colorScheme;
    expect(bar.value, 0.3);
    expect(bar.color, scheme.primary);
    expect(bar.backgroundColor, scheme.surfaceContainerHighest);
    expect(find.text(PlaybackProgress.elapsedLabel), findsOneWidget);
    expect(find.text('1:02:03'), findsOneWidget);
  });

  testWidgets('AC-22: at 200% text the row wraps without overflow', (
    tester,
  ) async {
    await _pumpProgress(tester, textScale: 2);
    tester.view.physicalSize = const Size(200, 640);
    await tester.pump();

    expect(tester.takeException(), isNull);
    final label = tester.getRect(find.text(PlaybackProgress.elapsedLabel));
    final time = tester.getRect(find.text('1:02:03'));
    expect(time.top, greaterThanOrEqualTo(label.bottom));
    expect(time.right, lessThanOrEqualTo(200));
  });

  testWidgets('AC-9: PlaybackProgress', (tester) async {
    await expectRendersCleanly(
      tester,
      const PlaybackProgress(progress: 0, elapsed: Duration.zero),
      find.text('0:00:00'),
    );
  });
}
