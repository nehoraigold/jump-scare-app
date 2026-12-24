import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../domain/movie.dart';
import '../domain/movie_load_failure.dart';
import '../domain/movie_reader.dart';
import 'movie_json_decoder.dart';

class HttpMovieReader implements MovieReader {
  HttpMovieReader({
    required http.Client client,
    required Uri baseUri,
    Duration timeout = _defaultTimeout,
  })  : _client = client,
        _moviesUri = baseUri.resolve(_moviesPath),
        _timeout = timeout;

  static const _defaultTimeout = Duration(seconds: 10);
  static const _moviesPath = 'movies';
  static const _successStatus = 200;

  final http.Client _client;
  final Uri _moviesUri;
  final Duration _timeout;

  @override
  Future<List<Movie>> readAll() async {
    final response = await _fetch();
    _ensureSuccess(response);
    return _decode(response.bodyBytes);
  }

  // Catches Exception only: an Error is a programming bug and must surface.
  Future<http.Response> _fetch() async {
    try {
      return await _client.get(_moviesUri).timeout(_timeout);
    } on Exception {
      throw const MovieNetworkFailure();
    }
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode != _successStatus) {
      throw MovieServerFailure(response.statusCode);
    }
  }

  // Decodes the raw bytes because `response.body` falls back to latin1 when
  // the server omits a charset, which garbles non-ASCII titles.
  List<Movie> _decode(Uint8List bodyBytes) {
    try {
      return MovieJsonDecoder.decodeList(utf8.decode(bodyBytes));
    } on FormatException {
      throw const MovieDataFailure();
    }
  }
}
