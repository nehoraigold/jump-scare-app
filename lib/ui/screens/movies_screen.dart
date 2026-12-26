import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movies_matching_title.dart';
import 'package:scaredy_cat/ui/components/app_header.dart';
import 'package:scaredy_cat/ui/components/logo_expression.dart';
import 'package:scaredy_cat/ui/components/movie_card.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';
import 'package:scaredy_cat/ui/components/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';
import 'package:scaredy_cat/ui/navigation/movie_route.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

class MoviesScreen extends StatefulWidget {
  final List<Movie> allMovies;

  const MoviesScreen(this.allMovies, {super.key});

  static const listHeading = 'All movies';
  static const emptyTitle = 'No movies found';
  static const emptyDetail = 'Try a different title.';

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final movies = moviesMatchingTitle(widget.allMovies, _query);
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(padding: _headerPadding, sliver: _header()),
          if (movies.isEmpty)
            _empty()
          else
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.screenEdge),
              sliver: _results(movies),
            ),
        ],
      ),
    );
  }

  static const _headerPadding = EdgeInsets.fromLTRB(
    AppSpacing.screenEdge,
    AppSpacing.screenEdge,
    AppSpacing.screenEdge,
    0,
  );

  Widget _header() => SliverList.list(
    children: [
      const AppHeader(),
      const SizedBox(height: AppSpacing.stackGap),
      MovieSearchField(onChanged: (value) => setState(() => _query = value)),
    ],
  );

  Widget _results(List<Movie> movies) => SliverList.separated(
    itemCount: movies.length + 1,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.stackGap),
    itemBuilder: (context, index) => index == 0
        ? const SectionHeading(MoviesScreen.listHeading)
        : _card(context, movies[index - 1]),
  );

  Widget _card(BuildContext context, Movie movie) =>
      MovieCard(movie: movie, onTap: () => MovieRoute.open(context, movie));

  Widget _empty() => const SliverFillRemaining(
    hasScrollBody: false,
    child: StatusView(
      leading: ScaredyCatLogo(LogoExpression.confused, size: AppSizes.logoHero),
      title: MoviesScreen.emptyTitle,
      detail: MoviesScreen.emptyDetail,
    ),
  );
}
