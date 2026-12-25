import 'package:http/http.dart' as http;
import 'package:jump_scare_app/data/movie_payload_decoder.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/domain/movie_reader.dart';

class HttpMovieReader implements MovieReader {
  HttpMovieReader({
    required this._client,
    required Uri baseUri,
    this._timeout = _defaultTimeout,
  }) : _moviesUri = baseUri.resolve(_moviesPath);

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
    // Decodes the raw bytes because `response.body` falls back to latin1 when
    // the server omits a charset, which garbles non-ASCII titles.
    return MoviePayloadDecoder.decode(response.bodyBytes);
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
}
