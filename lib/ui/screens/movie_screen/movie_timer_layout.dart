import 'dart:async';

import 'package:flutter/semantics.dart';

import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/tap_feedback.dart';
import 'package:jump_scare_app/ui/components/adjust_time_row.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/components/playback_progress.dart';
import 'package:jump_scare_app/ui/components/scare_countdown_hero.dart';
import 'package:jump_scare_app/ui/screens/movie_screen/movie_title_row.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// `MovieScreen` once the timer has started. Keeps the adjust row and the
/// control in thumb reach, and scrolls rather than overflow.
class MovieTimerLayout extends StatelessWidget {
  const MovieTimerLayout(this.title, this.playback, {super.key});

  final String title;
  final PlaybackController playback;

  // A minimum height instead of SliverFillRemaining, which measures intrinsic
  // heights that AdjustTimeRow's LayoutBuilder can't report.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenEdge),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: constraints.maxHeight - AppSpacing.screenEdge * 2,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [MovieTitleRow(title), _timer(), _controls(context)],
        ),
      ),
    ),
  );

  Widget _timer() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ScareCountdownHero(countdown: playback.countdown),
      const SizedBox(height: AppSpacing.xl),
      PlaybackProgress(progress: playback.progress, elapsed: playback.elapsed),
    ],
  );

  Widget _controls(BuildContext context) {
    final feedback = context.read<TapFeedback>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdjustTimeRow(
          canMoveBack: playback.canMoveBack,
          canMoveForward: playback.canMoveForward,
          onAdjust: (offset) =>
              _confirm(feedback, () => _adjust(context, offset)),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: PlaybackControl(
            isPlaying: playback.isPlaying,
            onPressed: () => _confirm(feedback, playback.toggle),
          ),
        ),
      ],
    );
  }

  /// The one place a playback control pairs its action with the tap haptic.
  static void _confirm(TapFeedback feedback, VoidCallback action) {
    feedback.confirmTap();
    action();
  }

  void _adjust(BuildContext context, Duration offset) {
    playback.adjustBy(offset);
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        AdjustTimeRow.movedTo(playback.elapsed),
        Directionality.of(context),
      ),
    );
  }
}
