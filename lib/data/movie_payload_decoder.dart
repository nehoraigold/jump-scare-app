import 'dart:convert';

import '../domain/movie.dart';
import '../domain/movie_load_failure.dart';
import 'movie_json_decoder.dart';

abstract final class MoviePayloadDecoder {
  /// Decodes UTF-8 JSON bytes in the `/movies` shape. Throws only
  /// [MovieDataFailure].
  static List<Movie> decode(List<int> bytes) {
    try {
      return MovieJsonDecoder.decodeList(utf8.decode(bytes));
    } on FormatException {
      throw const MovieDataFailure();
    }
  }
}
