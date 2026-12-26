import 'dart:async';

import 'package:jump_scare_app/application/movie_list_controller.dart';
import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/haptic_device.dart';
import 'package:jump_scare_app/domain/jump_scare_alert.dart';
import 'package:jump_scare_app/domain/movie_reader.dart';
import 'package:jump_scare_app/domain/playback_clock.dart';
import 'package:jump_scare_app/domain/tap_feedback.dart';
import 'package:jump_scare_app/ui/app_name.dart';
import 'package:jump_scare_app/ui/app_shell.dart';
import 'package:jump_scare_app/ui/navigation/app_destinations.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class JumpScareApp extends StatelessWidget {
  const JumpScareApp({
    required this.movieReader,
    required this.createPlaybackClock,
    required this.jumpScareAlert,
    required this.hapticDevice,
    required this.tapFeedback,
    super.key,
  });

  final MovieReader movieReader;

  /// A factory rather than an instance: [PlaybackController] disposes the
  /// clock it owns, so a remounted app must hand it a fresh one.
  final PlaybackClock Function() createPlaybackClock;
  final JumpScareAlert jumpScareAlert;
  final HapticDevice hapticDevice;
  final TapFeedback tapFeedback;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<HapticDevice>.value(value: hapticDevice),
        Provider<TapFeedback>.value(value: tapFeedback),
        ChangeNotifierProvider(create: (_) => MovieSelection()),
        ChangeNotifierProvider(
          create: (context) => PlaybackController(
            selection: context.read<MovieSelection>(),
            clock: createPlaybackClock(),
            alert: jumpScareAlert,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final controller = MovieListController(movieReader);
            unawaited(controller.load());
            return controller;
          },
        ),
      ],
      child: MaterialApp(
        title: appName,
        theme: AppTheme.build(),
        home: AppShell(destinations: appDestinations),
      ),
    );
  }
}
