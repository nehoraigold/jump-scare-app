import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/ui/formatting/movie_load_failure_message.dart';
import 'package:material_ui/material_ui.dart';

const _failures = <MovieLoadFailure>[
  MovieNetworkFailure(),
  MovieServerFailure(503),
  MovieDataFailure(),
];

void main() {
  test('AC-4: every failure kind has a non-empty, distinct title', () {
    final messages = _failures.map(MovieLoadFailureMessage.of).toList();

    for (final message in messages) {
      expect(message.title, isNotEmpty);
      expect(message.detail, isNotEmpty);
    }
    expect(messages.map((message) => message.title).toSet(), hasLength(3));
  });

  test('AC-4: a server failure names its status code', () {
    final message = MovieLoadFailureMessage.of(const MovieServerFailure(418));

    expect(message.detail, contains('418'));
  });

  test('AC-1, AC-2, AC-3: each kind has its icon', () {
    IconData iconOf(MovieLoadFailure failure) =>
        MovieLoadFailureMessage.of(failure).icon;

    expect(iconOf(const MovieNetworkFailure()), Icons.wifi_off_rounded);
    expect(iconOf(const MovieServerFailure(503)), Icons.error_outline_rounded);
    expect(iconOf(const MovieDataFailure()), Icons.error_outline_rounded);
  });
}
