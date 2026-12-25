import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:jump_scare_app/app/jump_scare_app.dart';
import 'package:jump_scare_app/app/movie_reader_factory.dart';
import 'package:jump_scare_app/data/backend_uri.dart';
import 'package:jump_scare_app/data/haptic_jump_scare_alert.dart';
import 'package:jump_scare_app/data/haptic_tap_feedback.dart';
import 'package:jump_scare_app/data/platform_haptic_device.dart';
import 'package:jump_scare_app/data/timer_playback_clock.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final movieReader = MovieReaderFactory.create(
    backendUrl: const String.fromEnvironment(BackendUri.environmentKey),
    bundle: rootBundle,
    createHttpClient: http.Client.new,
  );
  final hapticDevice = PlatformHapticDevice(
    platform: defaultTargetPlatform,
    isWeb: kIsWeb,
  );
  runApp(
    JumpScareApp(
      movieReader: movieReader,
      createPlaybackClock: TimerPlaybackClock.new,
      jumpScareAlert: HapticJumpScareAlert(hapticDevice),
      hapticDevice: hapticDevice,
      tapFeedback: const HapticTapFeedback(),
    ),
  );
}
