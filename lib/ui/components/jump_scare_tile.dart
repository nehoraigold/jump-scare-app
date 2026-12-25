import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/ui/components/jump_scare_type_style.dart';
import 'package:jump_scare_app/ui/formatting/format_duration.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// One jump scare: its type and time, with the description hidden until
/// tapped so the list never spoils the movie.
class JumpScareTile extends StatefulWidget {
  final JumpScare jumpScare;

  const JumpScareTile(this.jumpScare, {super.key});

  static const collapsedIcon = Icons.expand_more_rounded;
  static const expandedIcon = Icons.expand_less_rounded;

  @override
  State<JumpScareTile> createState() => _JumpScareTileState();
}

class _JumpScareTileState extends State<JumpScareTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = JumpScareTypeStyle.of(widget.jumpScare.type);
    final shape = _shape(theme.colorScheme);
    return ExpansionTile(
      shape: shape,
      collapsedShape: shape,
      backgroundColor: theme.colorScheme.surfaceContainer,
      collapsedBackgroundColor: theme.colorScheme.surfaceContainer,
      iconColor: theme.colorScheme.onSurface,
      collapsedIconColor: theme.colorScheme.onSurface,
      leading: ExcludeSemantics(
        child: Icon(style.icon, color: style.color(theme.colorScheme)),
      ),
      title: _title(theme, style.label),
      trailing: Icon(
        _isExpanded ? JumpScareTile.expandedIcon : JumpScareTile.collapsedIcon,
      ),
      expandedAlignment: Alignment.centerLeft,
      childrenPadding: _descriptionPadding,
      onExpansionChanged: (value) => setState(() => _isExpanded = value),
      children: [_description(theme)],
    );
  }

  static const _descriptionPadding = EdgeInsets.only(
    left: AppSpacing.md,
    right: AppSpacing.md,
    bottom: AppSpacing.md,
  );

  static ShapeBorder _shape(ColorScheme scheme) => RoundedRectangleBorder(
    side: BorderSide(color: scheme.outline),
    borderRadius: BorderRadius.circular(AppRadius.card),
  );

  Widget _title(ThemeData theme, String typeLabel) => Wrap(
    spacing: AppSpacing.sm,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        formatDuration(widget.jumpScare.time),
        style: theme.textTheme.titleLarge,
      ),
      Text(
        typeLabel,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  );

  Widget _description(ThemeData theme) => Text(
    widget.jumpScare.description,
    style: theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    ),
  );
}
