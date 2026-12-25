import 'package:jump_scare_app/application/haptic_check_controller.dart';
import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/haptic_status_card.dart';
import 'package:jump_scare_app/ui/components/primary_action_button.dart';
import 'package:jump_scare_app/ui/components/secondary_action_button.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Confirms the movie, lets the user test vibration, and starts the timer
/// when the movie itself begins. Shows no scares, so it can't spoil any.
class ReadyScreen extends StatelessWidget {
  const ReadyScreen(this.movie, {super.key});

  final Movie movie;

  static const instruction =
      'Press Start when the movie itself begins, after the trailers and ads.';
  static const testLabel = 'Test vibration';
  static const startLabel = 'Start';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenEdge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: SingleChildScrollView(child: _content(context))),
            const SizedBox(height: AppSpacing.stackGap),
            PrimaryActionButton(
              label: startLabel,
              icon: Icons.play_arrow_rounded,
              onPressed: () => _start(context),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _content(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.stackGap,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BackButton(onPressed: () => _popIfCurrent(context)),
        ),
        Text(movie.title, style: theme.textTheme.headlineSmall),
        Text(instruction, style: theme.textTheme.bodyLarge),
        const _HapticCheck(),
      ],
    );
  }

  void _start(BuildContext context) {
    if (!_isOnTop(context)) return;
    context.read<PlaybackController>().start();
    Navigator.of(context).pop();
  }

  void _popIfCurrent(BuildContext context) {
    if (_isOnTop(context)) Navigator.of(context).pop();
  }

  // Once Start or Back has popped this route, a second tap in the same frame
  // would otherwise pop the Movie screen too.
  static bool _isOnTop(BuildContext context) =>
      ModalRoute.isCurrentOf(context) ?? false;
}

class _HapticCheck extends StatelessWidget {
  const _HapticCheck();

  @override
  Widget build(BuildContext context) {
    final check = context.watch<HapticCheckController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.stackGap,
      children: [
        HapticStatusCard(
          status: check.status,
          onFelt: check.confirmFelt,
          onNotFelt: check.reportNotFelt,
        ),
        SecondaryActionButton(
          label: ReadyScreen.testLabel,
          icon: Icons.vibration,
          onPressed: check.canTest ? check.testVibration : null,
        ),
      ],
    );
  }
}
