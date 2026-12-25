import 'package:jump_scare_app/domain/jump_scare_tally.dart';
import 'package:jump_scare_app/domain/jump_scare_type.dart';
import 'package:jump_scare_app/ui/components/jump_scare_type_style.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A movie's scare counts as three equal stat tiles: total, major and minor.
class ScareSummary extends StatelessWidget {
  const ScareSummary(this.tally, {super.key});

  static const totalLabel = 'Scares';

  final JumpScareTally tally;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        _StatTile(count: tally.total, label: totalLabel),
        _StatTile(count: tally.major, label: _labelOf(JumpScareType.major)),
        _StatTile(count: tally.minor, label: _labelOf(JumpScareType.minor)),
      ],
    ),
  );

  static String _labelOf(JumpScareType type) =>
      JumpScareTypeStyle.of(type).label;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(child: MergeSemantics(child: _decorated(theme)));
  }

  Widget _decorated(ThemeData theme) => DecoratedBox(
    decoration: BoxDecoration(
      color: theme.colorScheme.surfaceContainer,
      border: Border.all(color: theme.colorScheme.outline),
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.sm,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _fitted(Text('$count', style: theme.textTheme.headlineSmall)),
          _fitted(
            Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// Each text is one word, which would break mid-word at large text sizes
  /// in a third of a phone's width, so it shrinks to fit instead.
  static Widget _fitted(Text text) =>
      FittedBox(fit: BoxFit.scaleDown, child: text);
}
