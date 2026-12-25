import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/movie_selection.dart';

import '../fakes/sample_movies.dart';

void main() {
  late MovieSelection selection;
  late int notifications;

  setUp(() {
    selection = MovieSelection();
    notifications = 0;
    selection.addListener(() => notifications++);
  });

  tearDown(() => selection.dispose());

  test('AC-1: selecting a movie stores it and notifies once', () {
    selection.select(SampleMovies.haunting);

    expect(selection.value, same(SampleMovies.haunting));
    expect(notifications, 1);
  });

  test('AC-2: selecting the same movie again does not notify', () {
    selection.select(SampleMovies.haunting);
    selection.select(SampleMovies.haunting);

    expect(notifications, 1);
  });

  test('a new selection starts empty', () {
    expect(selection.value, isNull);
    expect(notifications, 0);
  });

  test('selecting a different movie replaces it and notifies', () {
    selection.select(SampleMovies.haunting);
    selection.select(SampleMovies.quietFilm);

    expect(selection.value, same(SampleMovies.quietFilm));
    expect(notifications, 2);
  });
}
