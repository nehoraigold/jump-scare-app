import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/caps_heading.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The cat mark and the product name as a heading, in the display style.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  // The name is one word, so at large text it shrinks instead of breaking
  // mid-word.
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const ScaredyCatLogo(LogoExpression.normal, size: AppSizes.logoMark),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: CapsHeading(
            appName,
            style: Theme.of(context).textTheme.displaySmall,
          ),
        ),
      ),
    ],
  );
}
