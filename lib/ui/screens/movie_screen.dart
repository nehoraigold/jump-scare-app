import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/jump_scare_schedule.dart';
import 'package:jump_scare_app/domain/jump_scare_tally.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/jump_scare_tile.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/components/playback_progress.dart';
import 'package:jump_scare_app/ui/components/primary_action_button.dart';
import 'package:jump_scare_app/ui/components/scare_countdown_hero.dart';
import 'package:jump_scare_app/ui/components/scare_summary.dart';
import 'package:jump_scare_app/ui/components/section_heading.dart';
import 'package:jump_scare_app/ui/navigation/ready_route.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MovieScreen extends StatelessWidget {
  final Movie movie;

  const MovieScreen(this.movie, {super.key});

  static const watchLabel = 'Watch Movie';
  static const watchHint =
      'Tap when the movie itself begins, after trailers and ads.';
  static const jumpScaresHeading = 'Jump scares';

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();
    return Scaffold(
      body: SafeArea(
        child: playback.hasStarted
            ? _TimerLayout(movie.title, playback)
            : _idleLayout(context),
      ),
    );
  }

  Widget _idleLayout(BuildContext context) {
    final jumpScares = JumpScareSchedule(movie.jumpScares).inTimeOrder;
    final blocks = <Widget>[
      _TitleRow(movie.title),
      ..._idleBlocks(context),
      if (jumpScares.isNotEmpty) const SectionHeading(jumpScaresHeading),
      for (final jumpScare in jumpScares) JumpScareTile(jumpScare),
    ];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: ListView.separated(
        itemCount: blocks.length,
        itemBuilder: (_, index) => blocks[index],
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.stackGap),
      ),
    );
  }

  List<Widget> _idleBlocks(BuildContext context) {
    final tally = JumpScareTally(movie.jumpScares);
    return [
      if (!tally.isEmpty) ScareSummary(tally),
      PrimaryActionButton(
        label: watchLabel,
        icon: Icons.play_arrow_rounded,
        onPressed: () => ReadyRoute.open(context, movie),
      ),
      Text(
        watchHint,
        textAlign: TextAlign.center,
        style: AppTypography.muted(Theme.of(context)),
      ),
    ];
  }
}

/// Keeps the control in thumb reach, and scrolls rather than overflow.
class _TimerLayout extends StatelessWidget {
  const _TimerLayout(this.title, this.playback);

  final String title;
  final PlaybackController playback;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TitleRow(title),
              const Spacer(),
              ScareCountdownHero(countdown: playback.countdown),
              const SizedBox(height: AppSpacing.xl),
              PlaybackProgress(
                progress: playback.progress,
                elapsed: playback.elapsed,
              ),
              const Spacer(),
              Center(
                child: PlaybackControl(
                  isPlaying: playback.isPlaying,
                  onPressed: playback.toggle,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _TitleRow extends StatelessWidget {
  const _TitleRow(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const BackButton(),
      Flexible(
        child: Text(
          title,
          style: Theme.of(context).textTheme.headlineLarge,
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}
