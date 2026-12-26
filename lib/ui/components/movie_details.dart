import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/formatting/movie_detail_line.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

/// A movie's detail [lines] under its title: centered muted text with no gap
/// between lines.
class MovieDetails extends StatelessWidget {
  const MovieDetails(this.lines, {super.key});

  final List<MovieDetailLine> lines;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.muted(Theme.of(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final line in lines) _line(line, style)],
    );
  }

  // One label per line, so the visible separator is never read out.
  Widget _line(MovieDetailLine line, TextStyle style) => Semantics(
    label: line.spoken,
    excludeSemantics: true,
    child: Text(line.visible, textAlign: TextAlign.center, style: style),
  );
}
