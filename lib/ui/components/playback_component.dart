import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/ui/formatting/format_duration.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PlaybackComponent extends StatelessWidget {
  const PlaybackComponent({super.key});

  static const playLabel = 'Play';
  static const pauseLabel = 'Pause';

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final theme = Theme.of(context);

    return FractionallySizedBox(
      widthFactor: AppSizes.timerPanelWidthFactor,
      child: IntrinsicWidth(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: AppSizes.timerPanelWidth,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.screenEdge),
                    child: Text(
                      formatDuration(playback.elapsed),
                      style: AppTypography.timer(theme),
                    ),
                  ),
                  Ink(
                    decoration: ShapeDecoration(
                      color: theme.colorScheme.onPrimary,
                      shape: const CircleBorder(),
                    ),
                    child: IconButton(
                      onPressed: playback.toggle,
                      tooltip: playback.isPlaying ? pauseLabel : playLabel,
                      color: theme.colorScheme.primary,
                      icon: Icon(
                        playback.isPlaying ? Icons.pause : Icons.play_arrow,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
