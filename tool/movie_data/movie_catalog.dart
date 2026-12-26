import 'dart:convert';

import 'title_text.dart';

/// The bundled movie list, `assets/movies.json`, sorted by title because the
/// app lists movies in file order.
class MovieCatalog {
  const MovieCatalog(this.movies);

  factory MovieCatalog.parse(String source) => MovieCatalog(
    (jsonDecode(source) as List<Object?>).cast<Map<String, Object?>>(),
  );

  final List<Map<String, Object?>> movies;

  static const _encoder = JsonEncoder.withIndent('  ');

  /// Adds [movie], replacing an entry with the same title and year.
  MovieCatalog add(Map<String, Object?> movie) => MovieCatalog(
    [...movies.where((it) => _identity(it) != _identity(movie)), movie]
      ..sort((a, b) => _sortKey(a).compareTo(_sortKey(b))),
  );

  String render() => '${_encoder.convert(movies)}\n';

  static (Object?, Object?) _identity(Map<String, Object?> movie) =>
      (movie['title'], movie['year']);

  static String _sortKey(Map<String, Object?> movie) =>
      '${TitleText.withoutArticle('${movie['title']}')} ${movie['year']}';
}
