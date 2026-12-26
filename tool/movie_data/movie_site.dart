import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Downloads pages from wheresthejump.com at the pace its robots.txt asks for.
class MovieSite {
  MovieSite({
    required this._client,
    required this._cache,
    this._wait = _sleep,
    this._now = DateTime.now,
  });

  final http.Client _client;
  final Directory _cache;
  final Future<void> Function(Duration) _wait;
  final DateTime Function() _now;

  static final movieList = Uri.https('wheresthejump.com', '/full-movie-list/');
  static const crawlDelay = Duration(seconds: 20);
  static const _cacheLifetime = Duration(days: 1);
  static final _pageName = RegExp(r'^[a-z0-9-]+$');

  /// The page at [url], from the cache when it was downloaded in the last day.
  Future<String> read(Uri url) async {
    _checkIsSitePage(url);
    final cached = File('${_cache.path}/${url.pathSegments.first}.html');
    if (_isFresh(cached)) return cached.readAsStringSync();
    final body = await _download(url);
    cached
      ..createSync(recursive: true)
      ..writeAsStringSync(body)
      ..setLastModifiedSync(_now());
    return body;
  }

  Future<String> _download(Uri url) async {
    await _waitForTurn();
    final response = await _client.get(url);
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${response.statusCode}', uri: url);
    }
    return utf8.decode(response.bodyBytes);
  }

  // The last download is recorded on disk, so separate runs keep the pace too.
  Future<void> _waitForTurn() async {
    final marker = File('${_cache.path}/.last_download');
    if (marker.existsSync()) {
      final remaining = crawlDelay - _age(marker);
      if (remaining > Duration.zero) await _wait(remaining);
    }
    marker
      ..createSync(recursive: true)
      ..writeAsStringSync('')
      ..setLastModifiedSync(_now());
  }

  // Page links come from a downloaded page, so they aren't trusted. The page's
  // name becomes a file name, so it must not reach outside the cache folder.
  static void _checkIsSitePage(Uri url) {
    final isSitePage =
        url.isScheme('https') &&
        url.host == movieList.host &&
        url.pathSegments.isNotEmpty &&
        _pageName.hasMatch(url.pathSegments.first);
    if (!isSitePage) {
      throw FormatException('Not an HTTPS page on ${movieList.host}', '$url');
    }
  }

  bool _isFresh(File file) => file.existsSync() && _age(file) < _cacheLifetime;

  Duration _age(File file) => _now().difference(file.lastModifiedSync());

  static Future<void> _sleep(Duration delay) => Future.delayed(delay);
}
