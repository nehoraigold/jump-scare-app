import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/ui/components/primary_action_button.dart';
import 'package:jump_scare_app/ui/components/status_view.dart';
import 'package:jump_scare_app/ui/formatting/movie_load_failure_message.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class MovieLoadErrorView extends StatelessWidget {
  const MovieLoadErrorView(this.failure, {required this.onRetry, super.key});

  final MovieLoadFailure failure;
  final VoidCallback onRetry;

  static const retryLabel = 'Try again';

  @override
  Widget build(BuildContext context) {
    final message = MovieLoadFailureMessage.of(failure);
    return StatusView(
      leading: Icon(
        message.icon,
        size: AppSizes.statusIcon,
        color: Theme.of(context).colorScheme.error,
      ),
      title: message.title,
      detail: message.detail,
      action: PrimaryActionButton(label: retryLabel, onPressed: onRetry),
    );
  }
}
