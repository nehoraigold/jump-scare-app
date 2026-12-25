import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/data/bundled_movie_reader.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/domain/movie_reader.dart';

import '../fakes/fake_asset_bundle.dart';
import '../fakes/mock_backend.dart';
import '../fakes/movie_payloads.dart';

List<MovieReader> _bothReadersOver(List<int> bytes) => [
      MockBackend.respondingBytes(bytes),
      BundledMovieReader(
        bundle: FakeAssetBundle({BundledMovieReader.defaultAssetKey: bytes}),
      ),
    ];

List<Object?> _describe(Movie movie) => [
      movie.title,
      movie.director,
      movie.year,
      for (final scare in movie.jumpScares)
        [scare.time, scare.description, scare.type],
    ];

void main() {
  test('AC-11: the same payload gives the same movies from both sources',
      () async {
    final results = [
      for (final reader in _bothReadersOver(MoviePayloads.twoMovies))
        (await reader.readAll()).map(_describe).toList(),
    ];

    expect(results.first, isNotEmpty);
    expect(results.last, results.first);
  });

  test('AC-11: the same malformed payload fails the same way', () async {
    for (final bytes in MoviePayloads.malformed.values) {
      for (final reader in _bothReadersOver(bytes)) {
        await expectLater(reader.readAll(), throwsA(isA<MovieDataFailure>()));
      }
    }
  });
}
