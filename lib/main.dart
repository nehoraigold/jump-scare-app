// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'application/movie_list_controller.dart';
import 'application/movie_selection.dart';
import 'application/playback_controller.dart';
import 'data/backend_uri.dart';
import 'data/haptic_jump_scare_alert.dart';
import 'data/http_movie_reader.dart';
import 'data/timer_playback_clock.dart';
import 'domain/jump_scare_alert.dart';
import 'domain/movie_reader.dart';
import 'domain/playback_clock.dart';
import 'home_page.dart';
import 'ui/theme/app_theme.dart';

void main() {
  final movieReader = HttpMovieReader(
    client: http.Client(),
    baseUri: BackendUri.parse(
      const String.fromEnvironment(BackendUri.environmentKey),
    ),
  );
  runApp(MyApp(
    movieReader: movieReader,
    playbackClock: TimerPlaybackClock(),
    jumpScareAlert: const HapticJumpScareAlert(),
  ));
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
