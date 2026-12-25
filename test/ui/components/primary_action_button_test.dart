import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/primary_action_button.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

import 'component_harness.dart';

const _label = 'Start movie';
final _button = find.bySubtype<FilledButton>();

Size _buttonSize(WidgetTester tester) => tester.getSize(_button);

ButtonStyle _style(WidgetTester tester) =>
    tester.widget<FilledButton>(_button).style!;

void main() {
  testWidgets('AC-1: shows the label in a FilledButton with no icon', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );

    expect(find.text(_label), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('AC-2: a tap runs the callback exactly once', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () => taps++),
    );

    await tester.tap(_button);

    expect(taps, 1);
  });

  testWidgets('AC-3: shows the icon next to the label when one is given', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(
        label: _label,
        icon: Icons.play_arrow_rounded,
        onPressed: () {},
      ),
    );

    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.text(_label), findsOneWidget);
  });

  testWidgets('AC-4: fills the parent width at the minimum height', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );

    expect(_buttonSize(tester).width, phoneWidth);
    expect(
      _buttonSize(tester).height,
      greaterThanOrEqualTo(AppSizes.primaryActionHeight),
    );
  });

  testWidgets('AC-6: uses the primary colors, button radius and label type', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );
    final theme = appTheme(tester, _button);
    final style = _style(tester);

    expect(style.backgroundColor!.resolve({}), theme.colorScheme.primary);
    expect(style.foregroundColor!.resolve({}), theme.colorScheme.onPrimary);
    expect(style.textStyle!.resolve({}), theme.textTheme.labelLarge);
    expect(
      style.shape!.resolve({}),
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
    );
  });

  testWidgets('AC-7: is an enabled button named by its label', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      PrimaryActionButton(label: _label, onPressed: () {}),
    );

    expect(
      tester.getSemantics(_button),
      isSemantics(label: _label, isButton: true, isEnabled: true),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
