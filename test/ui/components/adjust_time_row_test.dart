import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/adjust_time_button.dart';
import 'package:jump_scare_app/ui/components/adjust_time_row.dart';
import 'package:material_ui/material_ui.dart';

import 'component_harness.dart';

const _labels = ['-30 s', '-15 s', '+15 s', '+30 s'];
const _spoken = [
  'Back 30 seconds',
  'Back 15 seconds',
  'Forward 15 seconds',
  'Forward 30 seconds',
];

Future<List<Duration>> _pumpRow(
  WidgetTester tester, {
  bool canMoveBack = true,
  bool canMoveForward = true,
  double textScale = 1.0,
}) async {
  final adjusted = <Duration>[];
  await pumpComponent(
    tester,
    AdjustTimeRow(
      canMoveBack: canMoveBack,
      canMoveForward: canMoveForward,
      onAdjust: adjusted.add,
    ),
    textScale: textScale,
  );
  return adjusted;
}

bool _isEnabled(WidgetTester tester, String label) => tester
    .widget<FilledButton>(
      find.ancestor(of: find.text(label), matching: find.byType(FilledButton)),
    )
    .enabled;

void main() {
  testWidgets('AC-1: four buttons in order, one call per tap', (tester) async {
    final adjusted = await _pumpRow(tester);

    final lefts = [for (final l in _labels) tester.getCenter(find.text(l)).dx];
    expect(lefts, orderedEquals([...lefts]..sort()));
    for (final label in _labels) {
      await tester.tap(find.text(label));
    }

    expect(adjusted, AdjustTimeRow.offsets);
    expect(AdjustTimeRow.offsets.map((offset) => offset.inSeconds), [
      -30,
      -15,
      15,
      30,
    ]);
  });

  testWidgets('AC-10: buttons are silent: no feedback, no platform call', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => calls.add(call),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pumpRow(tester);

    for (final label in _labels) {
      await tester.tap(find.text(label));
    }

    // Since #111 the app theme, not each button, turns feedback off.
    for (final button in tester.widgetList<FilledButton>(
      find.byType(FilledButton),
    )) {
      expect(button.style?.enableFeedback, isNull);
    }
    expect(
      appTheme(
        tester,
        find.byType(FilledButton).first,
      ).filledButtonTheme.style?.enableFeedback,
      isFalse,
    );
    expect(
      calls.map((call) => call.method),
      isNot(contains('SystemSound.play')),
    );
    expect(
      calls.map((call) => call.method),
      isNot(contains('HapticFeedback.vibrate')),
    );
  });

  testWidgets('AC-11: semantics labels, disabled state and 48 dp targets', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpRow(tester, canMoveBack: false);

    for (final (index, spoken) in _spoken.indexed) {
      final node = find.bySemanticsLabel(spoken);
      expect(node, findsOneWidget);
      expect(
        tester.getSemantics(node),
        isSemantics(label: spoken, isButton: true, isEnabled: index >= 2),
      );
      final size = tester.getSize(
        find.ancestor(
          of: find.text(_labels[index]),
          matching: find.byType(FilledButton),
        ),
      );
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    handle.dispose();
  });

  testWidgets('AC-12: back and forward buttons follow their flags', (
    tester,
  ) async {
    await _pumpRow(tester, canMoveBack: false);
    expect(_labels.map((l) => _isEnabled(tester, l)), [
      false,
      false,
      true,
      true,
    ]);

    await _pumpRow(tester, canMoveForward: false);
    expect(_labels.map((l) => _isEnabled(tester, l)), [
      true,
      true,
      false,
      false,
    ]);

    final adjusted = await _pumpRow(tester, canMoveForward: false);
    await tester.tap(find.text('+15 s'));
    expect(adjusted, isEmpty);
  });

  testWidgets('AC-9: the announcement and labels carry only times', (
    tester,
  ) async {
    expect(
      AdjustTimeRow.movedTo(const Duration(minutes: 12, seconds: 5)),
      'Moved to 0:12:05',
    );
    expect(
      const AdjustTimeButton(
        offset: Duration(seconds: -30),
        onPressed: null,
      ).semanticsLabel,
      'Back 30 seconds',
    );
  });

  testWidgets('E-9: at 200% text the row wraps to two rows of two', (
    tester,
  ) async {
    await _pumpRow(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    final first = tester.getCenter(find.text('-30 s'));
    expect(tester.getCenter(find.text('-15 s')).dy, first.dy);
    expect(tester.getCenter(find.text('+15 s')).dy, greaterThan(first.dy));
    expect(tester.getCenter(find.text('+15 s')).dx, first.dx);
  });

  testWidgets('E-9: at 100% text all four share one row', (tester) async {
    await _pumpRow(tester);

    final rows = {
      for (final label in _labels) tester.getCenter(find.text(label)).dy,
    };
    expect(rows, hasLength(1));
  });
}
