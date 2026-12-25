import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/ui/formatting/format_duration.dart';
import 'package:jump_scare_app/ui/theme/app_colors.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_shadows.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The timer panel: the elapsed time and a play/pause toggle.
///
/// It is as wide as [AppSizes.timerPanelMaxWidth] when there is room, and
/// narrower when there isn't.
class PlaybackComponent extends StatelessWidget {
  const PlaybackComponent({super.key});

  static const playLabel = 'Play';
  static const pauseLabel = 'Pause';

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.timerPanelMaxWidth,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: AppShadows.timerPanel,
          ),
          child: Row(
            children: [
              Flexible(child: _CountdownText(playback.elapsed)),
              _PlayToggle(playback),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountdownText extends StatelessWidget {
  const _CountdownText(this.elapsed);

  final Duration elapsed;

  // Shrinking the text on a narrow screen beats clipping or wrapping it.
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.screenEdge),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        formatDuration(elapsed),
        style: AppTypography.timer(Theme.of(context)),
      ),
    ),
  );
}

class _PlayToggle extends StatelessWidget {
  const _PlayToggle(this.playback);

  final PlaybackController playback;

  @override
  Widget build(BuildContext context) => Ink(
    decoration: const ShapeDecoration(
      color: AppColors.playToggle,
      shape: CircleBorder(),
    ),
    child: IconButton(
      onPressed: playback.toggle,
      tooltip: playback.isPlaying
          ? PlaybackComponent.pauseLabel
          : PlaybackComponent.playLabel,
      color: Theme.of(context).colorScheme.onPrimary,
      icon: Icon(playback.isPlaying ? Icons.pause : Icons.play_arrow),
    ),
  );
}
