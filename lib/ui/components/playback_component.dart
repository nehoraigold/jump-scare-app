import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/ui/formatting/format_duration.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PlaybackComponent extends StatelessWidget {
  const PlaybackComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.displaySmall!.copyWith(
      fontFamily: 'E1234',
      color: theme.colorScheme.onPrimary,
    );

    return FractionallySizedBox(
      widthFactor: 0.9,
      child: IntrinsicWidth(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 300,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.8),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(-3, 3), // changes position of shadow
                  ),
                ],
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      formatDuration(playback.elapsed),
                      style: textStyle,
                    ),
                  ),
                  Ink(
                    decoration: const ShapeDecoration(
                      color: Colors.yellow,
                      shape: CircleBorder(),
                    ),
                    child: IconButton(
                      onPressed: playback.toggle,
                      color: theme.colorScheme.onPrimary,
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
