import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/secondary_action_button.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

import 'component_harness.dart';

const _label = 'Test vibration';
final _button = find.bySubtype<OutlinedButton>();

ButtonStyle _style(WidgetTester tester) =>
    tester.widget<OutlinedButton>(_button).style!;

void main() {
  testWidgets('shows the label in an OutlinedButton with no icon', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      SecondaryActionButton(label: _label, onPressed: () {}),
    );

    expect(find.text(_label), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('shows the icon next to the label, and a tap runs once', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      SecondaryActionButton(
        label: _label,
        icon: Icons.vibration,
        onPressed: () => taps++,
      ),
    );

    await tester.tap(_button);

    expect(find.byIcon(Icons.vibration), findsOneWidget);
    expect(taps, 1);
  });

  testWidgets('a null callback renders it disabled', (tester) async {
    await pumpComponent(
      tester,
      const SecondaryActionButton(label: _label, onPressed: null),
    );

    expect(tester.widget<OutlinedButton>(_button).enabled, isFalse);
  });

  testWidgets('full width, primary height, outline border, onSurface label', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      SecondaryActionButton(label: _label, onPressed: () {}),
    );
    final scheme = appTheme(tester, _button).colorScheme;
    final style = _style(tester);
    final shape = style.shape?.resolve({}) as RoundedRectangleBorder?;

    expect(tester.getSize(_button).width, phoneWidth);
    expect(tester.getSize(_button).height, AppSizes.primaryActionHeight);
    expect(style.side?.resolve({})?.color, scheme.outline);
    expect(style.foregroundColor?.resolve({}), scheme.onSurface);
    expect(shape?.borderRadius, BorderRadius.circular(AppRadius.button));
  });
}
