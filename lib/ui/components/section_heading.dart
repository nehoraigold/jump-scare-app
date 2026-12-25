import 'package:jump_scare_app/ui/components/caps_heading.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A `label` heading above a group of content.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      CapsHeading(text, style: AppTypography.label(Theme.of(context)));
}
