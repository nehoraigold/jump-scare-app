import 'package:jump_scare_app/application/haptic_check_status.dart';
import 'package:jump_scare_app/ui/components/haptic_status_message.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Says in words whether the phone can vibrate, and after a test asks the
/// user whether they felt it.
class HapticStatusCard extends StatelessWidget {
  const HapticStatusCard({
    required this.status,
    required this.onFelt,
    required this.onNotFelt,
    super.key,
  });

  static const fade = Duration(milliseconds: 150);
  static const feltLabel = 'I felt it';
  static const notFeltLabel = "I didn't";

  final HapticCheckStatus status;
  final VoidCallback onFelt;
  final VoidCallback onNotFelt;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Semantics(
          liveRegion: true,
          child: AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : fade,
            child: _content(context),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) => Column(
    key: ValueKey(status),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _MessageRow(HapticStatusMessage.of(status)),
      if (status == HapticCheckStatus.sent)
        Wrap(
          alignment: WrapAlignment.end,
          children: [
            TextButton(onPressed: onFelt, child: const Text(feltLabel)),
            TextButton(onPressed: onNotFelt, child: const Text(notFeltLabel)),
          ],
        ),
    ],
  );
}

class _MessageRow extends StatelessWidget {
  const _MessageRow(this.message);

  final HapticStatusMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = message.isWarning ? scheme.error : scheme.onSurface;
    return Row(
      children: [
        ExcludeSemantics(
          child: Icon(
            message.icon,
            size: AppSizes.statusCardIcon,
            color: color,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            message.text,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
