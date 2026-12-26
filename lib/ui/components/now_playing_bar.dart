import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/ui/components/caps_text.dart';
import 'package:scaredy_cat/ui/components/floating_surface.dart';
import 'package:scaredy_cat/ui/components/now_playing_value.dart';
import 'package:scaredy_cat/ui/formatting/describe_duration.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// A glanceable bar for the movie that is playing: its title and the time to
/// the next jump scare, opening the movie when tapped anywhere on it.
///
/// It takes no jump scares, so it can never show a description.
class NowPlayingBar extends StatefulWidget {
  const NowPlayingBar({
    required this.title,
    required this.phase,
    required this.countdown,
    required this.onTap,
    super.key,
  });

  final String title;
  final PlaybackPhase phase;

  /// Null when no jump scare is left.
  final ScareCountdown? countdown;
  final VoidCallback onTap;

  @override
  State<NowPlayingBar> createState() => _NowPlayingBarState();
}

class _NowPlayingBarState extends State<NowPlayingBar> {
  String get _label => PlaybackPhaseLabel.of(widget.phase);

  // Announced by hand rather than as a live region, which would read the
  // whole bar every second. Not while another route covers the bar, where
  // the timer's own live region already says it.
  @override
  void didUpdateWidget(NowPlayingBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isNewLabel = PlaybackPhaseLabel.of(oldWidget.phase) != _label;
    if (!isNewLabel || ModalRoute.isCurrentOf(context) == false) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        _label,
        Directionality.of(context),
      ),
    );
  }

  String get _semanticsLabel {
    final countdown = widget.countdown;
    final showsTime =
        countdown != null &&
        (widget.phase == PlaybackPhase.counting ||
            widget.phase == PlaybackPhase.imminent);
    final state = showsTime
        ? '$_label, ${describeDuration(countdown.remaining)}'
        : _label;
    return 'Now playing: ${widget.title}. $state. Opens the movie.';
  }

  // The bar owns its margin, so a hidden bar leaves no gap behind.
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.screenEdge,
      AppSpacing.floatingBarGap,
      AppSpacing.screenEdge,
      AppSpacing.floatingBarGap,
    ),
    child: Semantics(
      button: true,
      label: _semanticsLabel,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: FloatingSurface(
        onTap: widget.onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.nowPlayingBarHeight,
          ),
          child: _content(Theme.of(context).colorScheme),
        ),
      ),
    ),
  );

  Widget _content(ColorScheme scheme) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(child: _titleBlock()),
        NowPlayingValue(phase: widget.phase, countdown: widget.countdown),
        Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
      ],
    ),
  );

  Widget _titleBlock() {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.fade,
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [...previous, ?current],
          ),
          child: CapsText(
            _label,
            key: ValueKey(_label),
            style: AppTypography.label(theme),
          ),
        ),
        Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}
