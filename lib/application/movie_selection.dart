import 'package:flutter/foundation.dart';

import 'package:jump_scare_app/domain/movie.dart';

/// Which movie the viewer has picked, if any.
class MovieSelection extends ChangeNotifier implements ValueListenable<Movie?> {
  Movie? _value;

  @override
  Movie? get value => _value;

  void select(Movie movie) => _set(movie);

  void clear() => _set(null);

  void _set(Movie? movie) {
    if (identical(movie, _value)) return;
    _value = movie;
    notifyListeners();
  }
}
