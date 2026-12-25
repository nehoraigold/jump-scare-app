import 'package:material_ui/material_ui.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:provider/provider.dart';

import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/ui/components/jump_scare_tile.dart';
import 'package:jump_scare_app/domain/movie.dart';

class MovieScreen extends StatelessWidget {
  final Movie movie;

  const MovieScreen(this.movie, {super.key});

  @override
  Widget build(BuildContext context) {
    final playback = context.watch<PlaybackController>();

    final widgets = <Widget>[];
    if (playback.hasStarted) {
      widgets.add(PlaybackComponent());
    } else {
      widgets.add(
        ElevatedButton.icon(
          icon: Icon(Icons.movie),
          label: Text("Watch Movie"),
          onPressed: playback.start,
        ),
      );
    }

    for (var js in movie.jumpScares) {
      widgets.add(JumpScareTile(js));
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: ListView(
            children: [
              Row(
                children: [
                  const BackButton(),
                  Center(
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
