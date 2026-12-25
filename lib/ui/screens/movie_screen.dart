import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/jump_scare_schedule.dart';
import 'package:jump_scare_app/domain/jump_scare_tally.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/jump_scare_tile.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:jump_scare_app/ui/components/primary_action_button.dart';
import 'package:jump_scare_app/ui/components/scare_summary.dart';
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
    final jumpScares = JumpScareSchedule(movie.jumpScares).inTimeOrder;
    final blocks = <Widget>[
      _TitleRow(movie.title),
      if (playback.hasStarted)
        const PlaybackComponent()
      else
        ..._idleBlocks(context),
      if (jumpScares.isNotEmpty) const _SectionHeading(jumpScaresHeading),
      for (final jumpScare in jumpScares) JumpScareTile(jumpScare),
    ];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: ListView.separated(
            itemCount: blocks.length,
            itemBuilder: (_, index) => blocks[index],
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.stackGap),
          ),
        ),
      ),
    );
  }

  List<Widget> _idleBlocks(BuildContext context) {
    final tally = JumpScareTally(movie.jumpScares);
    final theme = Theme.of(context);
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
        style: AppTypography.muted(theme),
      ),
    ];
  }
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

/// Upper case only on screen, so screen readers say the words instead of
/// spelling them out.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        semanticsLabel: text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
