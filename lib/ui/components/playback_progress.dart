import 'package:jump_scare_app/ui/formatting/format_duration.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// A bar showing how far playback is, with the elapsed time under it.
class PlaybackProgress extends StatelessWidget {
  const PlaybackProgress({
    required this.progress,
    required this.elapsed,
    super.key,
  });

  static const elapsedLabel = 'Elapsed';

  /// From 0 to 1.
  final double progress;

  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        LinearProgressIndicator(
          value: progress,
          minHeight: AppSizes.progressBar,
          color: theme.colorScheme.primary,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppSizes.progressBar / 2),
        ),
        // A Wrap, so at large text the time moves under the label instead of
        // being clipped.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(elapsedLabel, style: AppTypography.muted(theme)),
            Text(formatDuration(elapsed), style: theme.textTheme.titleLarge),
          ],
        ),
      ],
    );
  }
}
