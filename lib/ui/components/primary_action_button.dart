import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// The one full-width call to action on a screen, such as Start.
///
/// The height is a minimum, so large text grows the button instead of
/// clipping the label.
class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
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
      return FilledButton(onPressed: onPressed, style: style, child: text);
    }
    return FilledButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(iconData),
      label: text,
    );
  }

  ButtonStyle _style(ThemeData theme) => FilledButton.styleFrom(
    backgroundColor: theme.colorScheme.primary,
    foregroundColor: theme.colorScheme.onPrimary,
    minimumSize: const Size.fromHeight(AppSizes.primaryActionHeight),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
    ),
    textStyle: theme.textTheme.labelLarge,
  );
}
