import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/movie_reader_factory.dart';
import 'application/movie_list_controller.dart';
import 'application/movie_selection.dart';
import 'application/playback_controller.dart';
import 'data/backend_uri.dart';
import 'data/haptic_jump_scare_alert.dart';
import 'data/timer_playback_clock.dart';
import 'domain/jump_scare_alert.dart';
import 'domain/movie_reader.dart';
import 'domain/playback_clock.dart';
import 'home_page.dart';
import 'ui/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final movieReader = MovieReaderFactory.create(
    backendUrl: const String.fromEnvironment(BackendUri.environmentKey),
    bundle: rootBundle,
    createHttpClient: http.Client.new,
  );
  runApp(
    MyApp(
      movieReader: movieReader,
      playbackClock: TimerPlaybackClock(),
      jumpScareAlert: const HapticJumpScareAlert(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    required this.movieReader,
    required this.playbackClock,
    required this.jumpScareAlert,
    super.key,
  });

  final MovieReader movieReader;
  final PlaybackClock playbackClock;
  final JumpScareAlert jumpScareAlert;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MovieSelection()),
        ChangeNotifierProvider(
          create: (context) => PlaybackController(
            selection: context.read<MovieSelection>(),
            clock: playbackClock,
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
        home: const MyHomePage(),
      ),
    );
  }
}
