import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// The round play/pause toggle. It draws what [isPlaying] says and keeps no
/// state of its own, so the screen's state holder stays the only truth.
class PlaybackControl extends StatelessWidget {
  const PlaybackControl({
    required this.isPlaying,
    required this.onPressed,
    super.key,
  });

  static const playLabel = 'Play movie';
  static const pauseLabel = 'Pause movie';

  final bool isPlaying;

  /// Null renders the control disabled.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppSizes.playbackControl,
    child: IconButton.filled(
      onPressed: onPressed,
      tooltip: isPlaying ? pauseLabel : playLabel,
      iconSize: AppSizes.playbackControlIcon,
      style: IconButton.styleFrom(shape: const CircleBorder()),
      icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
    ),
  );
}
