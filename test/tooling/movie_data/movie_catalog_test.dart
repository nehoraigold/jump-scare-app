import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/movie_catalog.dart';

Map<String, Object?> _movie(String title, String year, [String? director]) => {
  'title': title,
  'year': year,
  'director': ?director,
};

void main() {
  final catalog = MovieCatalog([_movie('Alien', '1979'), _movie('Us', '2019')]);

  test('adds a movie in title order, ignoring a leading article', () {
    final titles = catalog
        .add(_movie('The Ring', '2002'))
        .movies
        .map((movie) => movie['title']);

    expect(titles, ['Alien', 'The Ring', 'Us']);
  });

  test('replaces a movie with the same title and year', () {
    final movies = catalog.add(_movie('Us', '2019', 'Jordan Peele')).movies;

    expect(movies, hasLength(2));
    expect(movies.last['director'], 'Jordan Peele');
  });

  test('keeps a remake with another year', () {
    expect(catalog.add(_movie('Us', '1991')).movies, hasLength(3));
  });

  test('the shipped file is exactly what the tool writes', () {
    final source = File('assets/movies.json').readAsStringSync();
    final shipped = MovieCatalog.parse(source);

    expect(shipped.add(shipped.movies.first).render(), source);
  });
}
