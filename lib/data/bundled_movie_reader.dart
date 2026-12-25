import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/movie.dart';
import '../domain/movie_load_failure.dart';
import '../domain/movie_reader.dart';
import 'movie_payload_decoder.dart';

class BundledMovieReader implements MovieReader {
  BundledMovieReader({
    required AssetBundle bundle,
    String assetKey = defaultAssetKey,
  })  : _bundle = bundle,
        _assetKey = assetKey;

  static const defaultAssetKey = 'assets/movies.json';

  final AssetBundle _bundle;
  final String _assetKey;

  @override
  Future<List<Movie>> readAll() async =>
      MoviePayloadDecoder.decode(await _loadBytes());

  // Also catches FlutterError, because that is how a missing asset is
  // reported: an expected data problem here, not a programming bug.
  Future<Uint8List> _loadBytes() async {
    try {
      final data = await _bundle.load(_assetKey);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } on FlutterError {
      throw const MovieDataFailure();
    } on Exception {
      throw const MovieDataFailure();
    }
  }
}
