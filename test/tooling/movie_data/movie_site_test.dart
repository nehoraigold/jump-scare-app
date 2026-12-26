import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../tool/movie_data/movie_site.dart';

Uri _page(String name) => Uri.https('wheresthejump.com', '/$name/');

void main() {
  late Directory cache;
  late List<Uri> requests;
  late List<Duration> waits;

  setUp(() {
    cache = Directory.systemTemp.createTempSync('movie_site');
    requests = [];
    waits = [];
  });
  tearDown(() => cache.deleteSync(recursive: true));

  MovieSite site({int status = 200}) => MovieSite(
    client: MockClient((request) async {
      requests.add(request.url);
      return http.Response.bytes(utf8.encode('Balagueró'), status);
    }),
    cache: cache,
    wait: (delay) async => waits.add(delay),
  );

  test(
    'waits the crawl delay between downloads, not before the first',
    () async {
      final pages = site();
      await pages.read(_page('one'));
      expect(waits, isEmpty);

      await pages.read(_page('two'));
      expect(waits, [const Duration(seconds: 20)]);
    },
  );

  test('reads a page as UTF-8 and downloads it only once', () async {
    expect(await site().read(_page('one')), 'Balagueró');
    expect(await site().read(_page('one')), 'Balagueró');
    expect(requests, [_page('one')]);
  });

  test('reports an error status and caches nothing', () async {
    await expectLater(
      site(status: 503).read(_page('one')),
      throwsA(isA<HttpException>()),
    );
    expect(cache.listSync(), isEmpty);
  });

  test('refuses other hosts', () async {
    await expectLater(
      site().read(Uri.https('example.com', '/one/')),
      throwsArgumentError,
    );
    expect(requests, isEmpty);
  });
}
