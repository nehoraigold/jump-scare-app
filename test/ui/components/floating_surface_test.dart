import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/floating_surface.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

import '../record_platform_messages.dart';
import 'component_harness.dart';

final _surface = find.byType(FloatingSurface);

Future<void> _pump(WidgetTester tester, {VoidCallback? onTap}) => pumpComponent(
  tester,
  FloatingSurface(
    onTap: onTap ?? () {},
    child: const SizedBox(width: 200, height: 56),
  ),
);

T _inside<T extends Widget>(WidgetTester tester) => tester.widget<T>(
  find.descendant(of: _surface, matching: find.byType(T)).first,
);

void main() {
  testWidgets('AC-15: the shadow and corners come from the tokens', (
    tester,
  ) async {
    await _pump(tester);

    final decoration =
        _inside<DecoratedBox>(tester).decoration as BoxDecoration;
    expect(decoration.boxShadow, AppElevation.floatingShadow);
    expect(decoration.borderRadius, BorderRadius.circular(AppRadius.card));
  });

  testWidgets('AC-15: the card is surfaceContainer with an outline, clipped', (
    tester,
  ) async {
    await _pump(tester);
    final scheme = appTheme(tester, _surface).colorScheme;

    final material = _inside<Material>(tester);
    final shape = material.shape! as RoundedRectangleBorder;
    expect(material.color, scheme.surfaceContainer);
    expect(material.clipBehavior, Clip.antiAlias);
    expect(shape.borderRadius, BorderRadius.circular(AppRadius.card));
    expect(shape.side.color, scheme.outline);
    expect(shape.side.width, 1);
  });

  testWidgets('AC-15: a tap calls onTap once, silently, pressed surfaceHigh', (
    tester,
  ) async {
    var taps = 0;
    await _pump(tester, onTap: () => taps++);
    final calls = recordPlatformCalls(tester);

    final ink = _inside<InkWell>(tester);
    expect(
      ink.highlightColor,
      appTheme(tester, _surface).colorScheme.surfaceContainerHighest,
    );
    await tester.tap(_surface);
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(calls, isEmpty);
  });
}
