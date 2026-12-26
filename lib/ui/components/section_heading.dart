import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/caps_heading.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// A `label` heading above a group of content.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      CapsHeading(text, style: AppTypography.label(Theme.of(context)));
}
