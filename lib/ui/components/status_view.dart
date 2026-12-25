import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// The one centered layout for full-screen loading, error and empty states.
///
/// [leading] is hidden from screen readers, so the text alone carries the
/// meaning, and [title] and [detail] are announced together as one live
/// region.
class StatusView extends StatelessWidget {
  const StatusView({
    required this.detail,
    this.leading,
    this.title,
    this.action,
    super.key,
  });

  final Widget? leading;
  final String detail;
  final String? title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final action = this.action;
    // Scrolls so long copy never clips at large text scales.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenEdge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (leading != null) ...[
              ExcludeSemantics(child: Center(child: leading)),
              const SizedBox(height: AppSpacing.stackGap),
            ],
            _message(Theme.of(context)),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.lg),
              action,
            ],
          ],
        ),
      ),
    );
  }

  Widget _message(ThemeData theme) {
    final title = this.title;
    return MergeSemantics(
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Text(
                title,
                textAlign: TextAlign.center,
                style: _titleStyle(theme),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              detail,
              textAlign: TextAlign.center,
              style: _detailStyle(theme),
            ),
          ],
        ),
      ),
    );
  }

  TextStyle? _titleStyle(ThemeData theme) =>
      theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.onSurface);

  TextStyle? _detailStyle(ThemeData theme) => theme.textTheme.bodyLarge
      ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
}
