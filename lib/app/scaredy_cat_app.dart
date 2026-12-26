import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_list_controller.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/domain/haptic_device.dart';
import 'package:scaredy_cat/domain/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/movie_reader.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';
import 'package:scaredy_cat/domain/tap_feedback.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/navigation/app_destinations.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

class ScaredyCatApp extends StatelessWidget {
  const ScaredyCatApp({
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
