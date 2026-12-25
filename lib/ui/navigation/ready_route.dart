import 'package:jump_scare_app/application/haptic_check_controller.dart';
import 'package:jump_scare_app/domain/haptic_device.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/screens/ready_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The page between a movie and its timer, pushed over the Movie screen.
///
/// Each visit gets its own [HapticCheckController], disposed with the route,
/// so a check never carries over from an earlier visit.
class ReadyRoute extends MaterialPageRoute<void> {
  ReadyRoute._(Movie movie)
    : super(
        builder: (_) => ChangeNotifierProvider(
          create: (context) =>
              HapticCheckController(context.read<HapticDevice>()),
          child: ReadyScreen(movie),
        ),
      );

  /// Pushes the Ready screen for [movie], unless this context's route is no
  /// longer on top.
  static void open(BuildContext context, Movie movie) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.of(context).push(ReadyRoute._(movie));
  }
}
