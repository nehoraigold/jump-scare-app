import 'package:material_ui/material_ui.dart';

/// The back button and the movie's title, at the top of `MovieScreen`.
class MovieTitleRow extends StatelessWidget {
  const MovieTitleRow(this.title, {this.maxLines, super.key});

  final String title;

  /// Null lets the title wrap freely (the idle layout).
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const BackButton(),
      Flexible(
        child: Text(
          title,
          style: Theme.of(context).textTheme.headlineLarge,
          textAlign: TextAlign.center,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
