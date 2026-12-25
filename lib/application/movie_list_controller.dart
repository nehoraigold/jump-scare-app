import 'package:flutter/foundation.dart';
import 'package:jump_scare_app/application/movie_list_state.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/domain/movie_reader.dart';

class MovieListController extends ChangeNotifier {
  MovieListController(this._reader);

  final MovieReader _reader;
  MovieListState _state = const MovieListLoading();
  bool _isLoading = false;
  bool _isDisposed = false;

  MovieListState get state => _state;

  /// Never throws, so callers may fire and forget it.
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    if (_state is! MovieListLoading) _setState(const MovieListLoading());
    final result = await _read();
    _isLoading = false;
    _setState(result);
  }

  Future<MovieListState> _read() async {
    try {
      final movies = await _reader.readAll();
      return MovieListLoaded(List.unmodifiable(movies));
    } on MovieLoadFailure catch (failure) {
      return MovieListFailed(failure);
    }
  }

  void _setState(MovieListState state) {
    _state = state;
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
