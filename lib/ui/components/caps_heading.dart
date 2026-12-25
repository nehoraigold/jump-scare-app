import 'package:jump_scare_app/ui/components/caps_text.dart';
import 'package:material_ui/material_ui.dart';

/// A heading shown in upper case and read by screen readers as written.
class CapsHeading extends StatelessWidget {
  const CapsHeading(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: CapsText(text, style: style));
}
