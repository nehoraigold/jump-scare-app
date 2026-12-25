import 'package:flutter/foundation.dart';

import 'package:jump_scare_app/domain/movie.dart';

/// The movie the viewer last opened; playback follows it.
class MovieSelection extends ChangeNotifier implements ValueListenable<Movie?> {
  Movie? _value;

  @override
  Movie? get value => _value;

  void select(Movie movie) {
    if (identical(movie, _value)) return;
    _value = movie;
    notifyListeners();
  }
}
