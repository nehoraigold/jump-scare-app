import 'package:jump_scare_app/application/playback_status.dart';
import 'package:jump_scare_app/domain/scare_countdown.dart';
import 'package:jump_scare_app/ui/components/caps_text.dart';
import 'package:jump_scare_app/ui/formatting/describe_duration.dart';
import 'package:jump_scare_app/ui/formatting/format_duration.dart';
import 'package:jump_scare_app/ui/theme/app_motion.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// The timer's main visual: a label, and the time to the next jump scare or
/// the finished check.
class ScareCountdownHero extends StatelessWidget {
  const ScareCountdownHero({
    required this.status,
    required this.countdown,
    super.key,
  });

  static const nextLabel = 'Next warning in';
  static const imminentLabel = 'Jump scare now';
  static const noMoreLabel = 'No more warnings';
  static const pausedLabel = 'Paused';
  static const finishedLabel = 'The movie is over';

  final PlaybackStatus status;

  /// Null when no jump scare is left.
  final ScareCountdown? countdown;

  @override
  Widget build(BuildContext context) {
    final countdown = this.countdown;
    final isFinished = status == PlaybackStatus.finished;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        _HeroLabel(_label),
        if (isFinished) const _FinishedIcon(),
        if (!isFinished && countdown != null) _CountdownNumber(countdown),
      ],
    );
  }

  String get _label => switch ((status, countdown)) {
    (PlaybackStatus.finished, _) => finishedLabel,
    (PlaybackStatus.paused, _) => pausedLabel,
    (_, null) => noMoreLabel,
    (_, ScareCountdown(isImminent: true)) => imminentLabel,
    _ => nextLabel,
  };
}

/// A live region, so a screen reader announces each new label once, when it
/// appears, instead of the number every second.
class _HeroLabel extends StatelessWidget {
  const _HeroLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: CapsText(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.label(Theme.of(context)),
    ),
  );
}

/// Decoration only: the live-region label above already says it.
class _FinishedIcon extends StatelessWidget {
  const _FinishedIcon();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(
      Icons.check_circle_outline_rounded,
      size: AppSizes.statusIcon,
      color: Theme.of(context).colorScheme.primary,
    ),
  );
}

class _CountdownNumber extends StatelessWidget {
  const _CountdownNumber(this.countdown);

  final ScareCountdown countdown;

  // Shrinking the number on a narrow screen or at large text beats clipping.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = countdown.isImminent
        ? theme.colorScheme.error
        : theme.colorScheme.onSurface;
    return Semantics(
      label: '${describeDuration(countdown.remaining)} to the next warning',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedDefaultTextStyle(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.fade,
            style: theme.textTheme.displayLarge!
                .merge(AppTypography.countdown)
                .copyWith(color: color),
            child: Text(formatCountdown(countdown.remaining)),
          ),
        ),
      ),
    );
  }
}
