import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(200, 200);

/// The two fills the logo sits on in the app, read from the theme.
final _fills = <String, Color Function(ColorScheme)>{
  'background': (scheme) => scheme.surface,
  'surface': (scheme) => scheme.surfaceContainer,
};

Widget _logoOn(LogoExpression expression, Color Function(ColorScheme) fill) =>
    Builder(
      builder: (context) => ColoredBox(
        color: fill(Theme.of(context).colorScheme),
        child: Center(
          child: ScaredyCatLogo(expression, size: AppSizes.logoHero),
        ),
      ),
    );

void main() {
  for (final expression in LogoExpression.values) {
    for (final MapEntry(key: fillName, value: fill) in _fills.entries) {
      testGolden(
        '#159 AC-13: the ${expression.name} cat on $fillName',
        goldenFile: 'goldens/logo/${expression.name}_on_$fillName.png',
        surface: _surfaceSize,
        pumpState: (tester) async {
          await tester.pumpWidget(GoldenFrame(_logoOn(expression, fill)));
          await tester.pump();
        },
      );
    }
  }
}
