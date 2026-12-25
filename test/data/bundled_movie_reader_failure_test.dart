import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/data/bundled_movie_reader.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';

import '../fakes/fake_asset_bundle.dart';
import '../fakes/movie_payloads.dart';

void main() {
  const key = BundledMovieReader.defaultAssetKey;

  test('AC-4: a missing asset is a data failure, not a FlutterError', () async {
    final reader = BundledMovieReader(bundle: FakeAssetBundle());

    await expectLater(reader.readAll(), throwsA(isA<MovieDataFailure>()));
  });

  test('AC-5: any other load exception is a data failure', () async {
    final bundle = FakeAssetBundle({key: MoviePayloads.twoMovies})
      ..failWith(Exception('disk error'));

    await expectLater(
      BundledMovieReader(bundle: bundle).readAll(),
      throwsA(isA<MovieDataFailure>()),
    );
  });

  group('AC-6: malformed content is a data failure', () {
    MoviePayloads.malformed.forEach((name, bytes) {
      test(name, () async {
        final reader = BundledMovieReader(
          bundle: FakeAssetBundle({key: bytes}),
        );

        await expectLater(reader.readAll(), throwsA(isA<MovieDataFailure>()));
      });
    });
  });

  test('AC-8: a retry after a failure reloads the asset', () async {
    final bundle = FakeAssetBundle();
    final reader = BundledMovieReader(bundle: bundle);
    await expectLater(reader.readAll(), throwsA(isA<MovieDataFailure>()));

    bundle.put(key, MoviePayloads.twoMovies);

    expect(await reader.readAll(), hasLength(2));
    expect(bundle.loadedKeys, [key, key]);
  });
}
