import 'dart:convert';

import 'package:jump_scare_app/data/movie_json_decoder.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';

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
