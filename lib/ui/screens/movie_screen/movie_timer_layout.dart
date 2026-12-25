import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/ui/components/playback_progress.dart';
import 'package:jump_scare_app/ui/components/scare_countdown_hero.dart';
import 'package:jump_scare_app/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:jump_scare_app/ui/screens/movie_screen/movie_title_row.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// `MovieScreen` once the timer has started. The controls are pinned to the
/// bottom, in thumb reach at any text size; only the content above scrolls.
class MovieTimerLayout extends StatelessWidget {
  const MovieTimerLayout(this.title, this.playback, {super.key});

  final String title;
  final PlaybackController playback;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.screenEdge),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _topBlock()),
        MovieTimerControls(playback),
      ],
    ),
  );

  // A minimum height instead of SliverFillRemaining, which measures intrinsic
  // heights that AdjustTimeRow's LayoutBuilder can't report.
  // spaceBetween over an empty last child keeps the timer centered between
  // the title and the controls, where it sat before they were pinned; the
  // symmetric padding adds the md gap above the controls without moving it.
  Widget _topBlock() => LayoutBuilder(
    builder: (context, constraints) {
      final isLargeText = _isLargeText(context);
      return SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MovieTitleRow(title, maxLines: isLargeText ? 1 : 2),
              Padding(
                padding: EdgeInsets.only(
                  top: isLargeText ? 0 : AppSpacing.md,
                  bottom: AppSpacing.md,
                ),
                child: _timer(),
              ),
              const SizedBox.shrink(),
            ],
          ),
        ),
      );
    },
  );

  static bool _isLargeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) >= AppTypography.largeTextScale;

  Widget _timer() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ScareCountdownHero(countdown: playback.countdown),
      const SizedBox(height: AppSpacing.xl),
      PlaybackProgress(progress: playback.progress, elapsed: playback.elapsed),
    ],
  );
}
