import 'dart:convert';

import '../domain/jump_scare.dart';
import '../domain/movie.dart';
import 'json_field.dart';
import 'jump_scare_json_decoder.dart';

abstract final class MovieJsonDecoder {
  /// Throws only [FormatException], so callers can map every decoding
  /// problem to a single failure.
  static List<Movie> decodeList(String body) => switch (jsonDecode(body)) {
        final List<Object?> items => items.map(_decodeMovie).toList(),
        _ => throw const FormatException('The movie list must be a JSON array'),
      };

  static Movie _decodeMovie(Object? json) => switch (json) {
        final Map<String, Object?> fields && {'title': final String title} =>
          Movie(
            title: title,
            director: JsonField.optionalString(fields, 'director'),
            year: JsonField.optionalString(fields, 'year'),
            jumpScares: _decodeJumpScares(fields['jumpScares']),
          ),
        _ => throw const FormatException(
            'A movie must be an object with a string "title"',
          ),
      };

  static List<JumpScare> _decodeJumpScares(Object? json) => switch (json) {
        null => const [],
        final List<Object?> items =>
          List.unmodifiable(items.map(JumpScareJsonDecoder.decode)),
        _ => throw const FormatException('"jumpScares" must be a JSON array'),
      };
}
