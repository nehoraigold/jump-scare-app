import 'dart:async';

import 'package:flutter/semantics.dart';

import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/tap_feedback.dart';
import 'package:jump_scare_app/ui/components/adjust_time_row.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The timer's pinned bottom block: the adjust row above the play/pause
/// control. Each tap gets the light tap haptic, and moving the time also
/// tells screen readers where it moved to.
class MovieTimerControls extends StatelessWidget {
  const MovieTimerControls(this.playback, {super.key});

  final PlaybackController playback;

  @override
  Widget build(BuildContext context) {
    final feedback = context.read<TapFeedback>();
    return Column(
      mainAxisSize: MainAxisSize.min,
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
