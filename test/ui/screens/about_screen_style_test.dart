import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../app_harness.dart';

const _statusBarHeight = 40.0;

Finder _inAbout(Finder matching) =>
    find.descendant(of: find.byType(AboutScreen), matching: matching);

final _heading = _inAbout(find.text(AboutScreen.heading));
final _body = _inAbout(find.text(AboutScreen.body));

Future<void> _openAbout(WidgetTester tester) async {
  await AppHarness(const []).pump(tester);
  await tester.tap(find.text('About'));
  await tester.pumpAndSettle();
}

TextTheme _textTheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(AboutScreen))).textTheme;

void main() {
  testWidgets('AC-2: the heading uses the headline role', (tester) async {
    await _openAbout(tester);

    final heading = tester.widget<Text>(_heading);

    expect(heading.style, _textTheme(tester).headlineSmall);
  });

  testWidgets('AC-3: the body uses the body role', (tester) async {
    await _openAbout(tester);

    final body = tester.widget<Text>(_body);

    expect(body.style, _textTheme(tester).bodyLarge);
  });

  testWidgets('AC-4: text inherits onSurface and never uses the accent', (
    tester,
  ) async {
    await _openAbout(tester);
    final colors = Theme.of(tester.element(find.byType(AboutScreen)))
        .colorScheme;

    for (final finder in [_heading, _body]) {
      final text = tester.widget<Text>(finder);
      final rendered = tester.renderObject<RenderParagraph>(finder);
      expect(text.selectionColor, isNull);
      expect(rendered.text.style?.color, colors.onSurface);
      expect(rendered.text.style?.color, isNot(colors.primary));
    }
  });

  testWidgets('AC-5: the heading is a header and the body is plain text', (
    tester,
  ) async {
    await _openAbout(tester);

    expect(
      tester.getSemantics(_heading),
      matchesSemantics(label: AboutScreen.heading, isHeader: true),
    );
    expect(
      tester.getSemantics(_body),
      matchesSemantics(label: AboutScreen.body),
    );
  });

  testWidgets('AC-7: the heading stays below the status bar', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: _statusBarHeight);
    tester.view.viewPadding = const FakeViewPadding(top: _statusBarHeight);
    addTearDown(tester.view.reset);

    await _openAbout(tester);

    expect(
      tester.getTopLeft(_heading).dy,
      greaterThanOrEqualTo(_statusBarHeight + AppSpacing.xl),
    );
  });
}
