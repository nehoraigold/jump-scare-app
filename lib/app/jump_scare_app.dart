import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../application/movie_list_controller.dart';
import '../application/movie_selection.dart';
import '../application/playback_controller.dart';
import '../domain/jump_scare_alert.dart';
import '../domain/movie_reader.dart';
import '../domain/playback_clock.dart';
import '../ui/app_shell.dart';
import '../ui/navigation/app_destinations.dart';
import '../ui/theme/app_theme.dart';

class JumpScareApp extends StatelessWidget {
  const JumpScareApp({
    required this.movieReader,
    required this.createPlaybackClock,
    required this.jumpScareAlert,
    super.key,
  });

  final MovieReader movieReader;

  /// A factory rather than an instance: [PlaybackController] disposes the
  /// clock it owns, so a remounted app must hand it a fresh one.
  final PlaybackClock Function() createPlaybackClock;
  final JumpScareAlert jumpScareAlert;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieSelection()),
        ChangeNotifierProvider(
          create: (context) => PlaybackController(
            selection: context.read<MovieSelection>(),
            clock: createPlaybackClock(),
            alert: jumpScareAlert,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MovieListController(movieReader)..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Jump Scare Alert',
        theme: AppTheme.build(),
        home: AppShell(destinations: appDestinations),
      ),
    );
  }
}
