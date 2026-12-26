import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Downloads pages from wheresthejump.com at the pace its robots.txt asks for.
class MovieSite {
  MovieSite({required this._client, required this._cache, this._wait = _sleep});

  final http.Client _client;
  final Directory _cache;
  final Future<void> Function(Duration) _wait;
  bool _hasRequested = false;

  static final movieList = Uri.https('wheresthejump.com', '/full-movie-list/');
  static const crawlDelay = Duration(seconds: 20);
  static const _cacheLifetime = Duration(days: 1);

  /// The page at [url], from the cache when it was downloaded in the last day.
  Future<String> read(Uri url) async {
    final cached = File('${_cache.path}/${url.pathSegments.first}.html');
    if (_isFresh(cached)) return cached.readAsStringSync();
    final body = await _download(url);
    cached
      ..createSync(recursive: true)
      ..writeAsStringSync(body);
    return body;
  }

  Future<String> _download(Uri url) async {
    if (url.host != movieList.host) {
      throw ArgumentError.value(url, 'url', 'is not on ${movieList.host}');
    }
    if (_hasRequested) await _wait(crawlDelay);
    _hasRequested = true;
    final response = await _client.get(url);
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${response.statusCode}', uri: url);
    }
    return utf8.decode(response.bodyBytes);
  }

  static bool _isFresh(File file) =>
      file.existsSync() &&
      DateTime.now().difference(file.lastModifiedSync()) < _cacheLifetime;

  static Future<void> _sleep(Duration delay) => Future.delayed(delay);
}
