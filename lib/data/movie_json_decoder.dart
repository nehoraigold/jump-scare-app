import 'dart:convert';

import 'package:jump_scare_app/data/clock_time.dart';
import 'package:jump_scare_app/data/json_field.dart';
import 'package:jump_scare_app/data/jump_scare_json_decoder.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/movie.dart';

abstract final class MovieJsonDecoder {
  /// Throws only [FormatException], so callers can map every decoding
  /// problem to a single failure.
  static List<Movie> decodeList(String body) => switch (jsonDecode(body)) {
    final List<Object?> items => items.map(_decodeMovie).toList(),
    _ => throw const FormatException('The movie list must be a JSON array'),
  };

  static Movie _decodeMovie(Object? json) => switch (json) {
    final Map<String, Object?> fields && {'title': final String title} => Movie(
      title: title,
      director: JsonField.optionalString(fields, 'director'),
      year: JsonField.optionalString(fields, 'year'),
      jumpScares: _decodeJumpScares(fields['jumpScares']),
      runtime: _decodeRuntime(JsonField.optionalString(fields, 'runtime')),
    ),
    _ => throw const FormatException(
      'A movie must be an object with a string "title"',
    ),
  };

  static Duration? _decodeRuntime(String? text) {
    if (text == null) return null;
    final runtime = ClockTime.parse(text);
    if (runtime == Duration.zero) {
      throw FormatException('"runtime" must be after 0:00:00', text);
    }
    return runtime;
  }

  static List<JumpScare> _decodeJumpScares(Object? json) => switch (json) {
    null => const [],
    final List<Object?> items => List.unmodifiable(
      items.map(JumpScareJsonDecoder.decode),
    ),
    _ => throw const FormatException('"jumpScares" must be a JSON array'),
  };
}
