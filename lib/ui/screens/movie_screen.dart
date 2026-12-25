import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/jump_scare_schedule.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/jump_scare_tile.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MovieScreen extends StatelessWidget {
  final Movie movie;

  const MovieScreen(this.movie, {super.key});

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();

    final widgets = <Widget>[];
    if (playback.hasStarted) {
      widgets.add(const PlaybackComponent());
    } else {
      widgets.add(
        ElevatedButton.icon(
          icon: const Icon(Icons.movie),
          label: const Text('Watch Movie'),
          onPressed: playback.start,
        ),
      );
    }

    for (final jumpScare in JumpScareSchedule(movie.jumpScares).inTimeOrder) {
      widgets.add(JumpScareTile(jumpScare));
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: ListView(
            children: [
              Row(
                children: [
                  const BackButton(),
                  Flexible(
                    child: Text(
                      movie.title,
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              ...widgets,
            ],
          ),
        ),
      ),
    );
  }
}
