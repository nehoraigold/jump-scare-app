import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jump_scare_app/data/http_movie_reader.dart';

/// Builds [HttpMovieReader]s over a [MockClient], so no test touches the
/// network.
abstract final class MockBackend {
  static final baseUri = Uri.parse('https://api.example.com/v1/');

  static HttpMovieReader withHandler(
    MockClientHandler handler, {
    Duration timeout = const Duration(seconds: 10),
  }) =>
      HttpMovieReader(
        client: MockClient(handler),
        baseUri: baseUri,
        timeout: timeout,
      );

  static HttpMovieReader respondingBytes(List<int> bytes, {int status = 200}) =>
      withHandler((_) async => http.Response.bytes(bytes, status));

  static HttpMovieReader respondingJson(Object? json) =>
      respondingBytes(utf8.encode(jsonEncode(json)));

  static HttpMovieReader respondingText(String body, {int status = 200}) =>
      respondingBytes(utf8.encode(body), status: status);
}
