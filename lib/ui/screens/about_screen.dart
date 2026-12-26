import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String heading = 'About';
  static const String body =
      'This app was created by Ori Gold after being dragged kicking and screaming to countless scary movies by his partner.';

  /// The tab's [Scaffold] has no app bar, so [SafeArea] keeps the heading out
  /// from under the status bar and notch.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenEdge,
          AppSpacing.xl,
          AppSpacing.screenEdge,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ScaredyCatLogo(
              LogoExpression.normal,
              size: AppSizes.logoHero,
            ),
            const SizedBox(height: AppSpacing.stackGap),
            Semantics(
              header: true,
              child: Text(heading, style: textTheme.headlineSmall),
            ),
            const SizedBox(height: AppSpacing.stackGap),
            Text(body, style: textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
