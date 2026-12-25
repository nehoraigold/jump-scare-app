import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'app/movie_reader_factory.dart';
import 'app/jump_scare_app.dart';
import 'data/backend_uri.dart';
import 'data/haptic_jump_scare_alert.dart';
import 'data/timer_playback_clock.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final movieReader = MovieReaderFactory.create(
    backendUrl: const String.fromEnvironment(BackendUri.environmentKey),
    bundle: rootBundle,
    createHttpClient: http.Client.new,
  );
  runApp(
    JumpScareApp(
      movieReader: movieReader,
      createPlaybackClock: TimerPlaybackClock.new,
      jumpScareAlert: const HapticJumpScareAlert(),
    ),
  );
}
