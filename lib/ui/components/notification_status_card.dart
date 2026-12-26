import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/notification_status_message.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/status_card.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Says in words whether the phone warns while the app is hidden, and until
/// the viewer has been asked, offers to turn that on. Shows nothing where
/// the platform has no background warnings.
class NotificationStatusCard extends StatelessWidget {
  const NotificationStatusCard({
    required this.access,
    required this.onTurnOn,
    super.key,
  });

  final BackgroundWarningAccess access;
  final VoidCallback onTurnOn;

  @override
  Widget build(BuildContext context) {
    final message = NotificationStatusMessage.of(access);
    if (message == null) return const SizedBox.shrink();
    return StatusCard(
      message: message,
      stateKey: access,
      action: access == BackgroundWarningAccess.notRequested
          ? _turnOnButton()
          : null,
    );
  }

  Widget _turnOnButton() => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: SecondaryActionButton(
      label: NotificationStatusMessage.turnOnLabel,
      onPressed: onTurnOn,
    ),
  );
}
