import 'package:material_ui/material_ui.dart';

/// The back button and the movie's title, at the top of `MovieScreen`.
class MovieTitleRow extends StatelessWidget {
  const MovieTitleRow(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const BackButton(),
      Flexible(
        child: Text(
          title,
          style: Theme.of(context).textTheme.headlineLarge,
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}
