import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/data/bundled_movie_reader.dart';
import 'package:jump_scare_app/domain/movie.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<List<Movie>> readShippedMovies() =>
      BundledMovieReader(bundle: rootBundle).readAll();

  test('AC-12: the shipped asset loads through the real bundle', () async {
    final movies = await readShippedMovies();

    expect(movies.length, greaterThanOrEqualTo(2));
    for (final movie in movies) {
      expect(movie.title.trim(), isNotEmpty);
    }
  });

  test(
    'AC-13: the sample has ordered jump scares and non-ASCII text',
    () async {
      final movies = await readShippedMovies();
      final scared = movies.where((movie) => movie.jumpScares.isNotEmpty);

      expect(scared, isNotEmpty);
      for (final movie in scared) {
        final times = movie.jumpScares.map((scare) => scare.time).toList();
        expect(times, [...times]..sort(), reason: movie.title);
      }
      final texts = [
        for (final movie in movies) ...[
          movie.title,
          for (final scare in movie.jumpScares) scare.description,
        ],
      ];
      expect(
        texts.any((text) => text.runes.any((rune) => rune > 0x7F)),
        isTrue,
      );
    },
  );

  test(
    '#106 AC-25: the sample covers movies with and without a runtime',
    () async {
      final runtimes = {
        for (final movie in await readShippedMovies())
          movie.title: movie.runtime,
      };

      expect(runtimes, {
        'Sample: The Hollow House': const Duration(hours: 1, minutes: 35),
        'Sample: Whispering Pines': const Duration(hours: 1, minutes: 28),
        'Sample: A Quiet Evening': null,
      });
    },
  );

  test('AC-14: pubspec.yaml declares the asset under flutter: assets:', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declaration = RegExp(
      r'^  assets:\n    - assets/movies\.json$',
      multiLine: true,
    );

    expect(pubspec, matches(declaration));
  });
}
