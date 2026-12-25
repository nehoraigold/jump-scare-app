import 'package:material_ui/material_ui.dart';

/// Upper case only on screen, so screen readers say the words instead of
/// spelling them out.
class CapsText extends StatelessWidget {
  const CapsText(this.text, {this.style, this.textAlign, super.key});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    semanticsLabel: text,
    textAlign: textAlign,
    style: style,
  );
}
