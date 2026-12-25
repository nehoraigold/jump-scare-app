import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// A full-width outlined action that sits below the primary one, such as
/// Test vibration.
///
/// The height is a minimum, so large text grows the button instead of
/// clipping the label.
class SecondaryActionButton extends StatelessWidget {
  const SecondaryActionButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = _style(Theme.of(context));
    final text = Text(label, textAlign: TextAlign.center);
    final iconData = icon;
    if (iconData == null) {
      return OutlinedButton(onPressed: onPressed, style: style, child: text);
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(iconData),
      label: text,
    );
  }

  ButtonStyle _style(ThemeData theme) => OutlinedButton.styleFrom(
    foregroundColor: theme.colorScheme.onSurface,
    side: BorderSide(color: theme.colorScheme.outline),
    minimumSize: const Size.fromHeight(AppSizes.primaryActionHeight),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    ),
    textStyle: theme.textTheme.labelLarge,
  );
}
