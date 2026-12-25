import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:jump_scare_app/data/backend_uri.dart';
import 'package:jump_scare_app/data/bundled_movie_reader.dart';
import 'package:jump_scare_app/data/http_movie_reader.dart';
import 'package:jump_scare_app/domain/movie_reader.dart';

abstract final class MovieReaderFactory {
  /// A blank [backendUrl] means no backend is configured, so the bundled data
  /// is used. A set but invalid URL still fails fast, so a typo can't quietly
  /// ship stale bundled data.
  static MovieReader create({
    required String backendUrl,
    required AssetBundle bundle,
    required http.Client Function() createHttpClient,
  }) {
    if (backendUrl.trim().isEmpty) {
      return BundledMovieReader(bundle: bundle);
    }
    final baseUri = BackendUri.parse(backendUrl);
    return HttpMovieReader(client: createHttpClient(), baseUri: baseUri);
  }
}
