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

  test('waits out the crawl delay between downloads, across runs', () async {
    await site().read(_page('one'));
    expect(waits, isEmpty);

    await site().read(_page('two'));
    expect(waits.single, greaterThan(const Duration(seconds: 10)));
    expect(waits.single, lessThanOrEqualTo(MovieSite.crawlDelay));
  });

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
    expect(File('${cache.path}/one.html').existsSync(), isFalse);
  });

  test('refuses other hosts, plain HTTP and links with no page', () async {
    for (final url in [
      Uri.https('example.com', '/one/'),
      Uri.http('wheresthejump.com', '/one/'),
      Uri.https('wheresthejump.com'),
      Uri.https('wheresthejump.com', '/'),
    ]) {
      await expectLater(
        site().read(url),
        throwsFormatException,
        reason: '$url',
      );
    }
    expect(requests, isEmpty);
  });
}
