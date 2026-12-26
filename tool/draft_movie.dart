import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'movie_data/movie_draft.dart';
import 'movie_data/movie_index.dart';
import 'movie_data/movie_listing.dart';
import 'movie_data/movie_page.dart';
import 'movie_data/movie_site.dart';

const _workFolder = 'build/movie_data';
const _usage = 'Usage: dart run tool/draft_movie.dart "<title>" [year]';

/// Looks a movie up on wheresthejump.com and writes a draft for
/// `tool/add_movie.dart`.
Future<void> main(List<String> arguments) async {
  if (arguments.isEmpty || arguments.length > 2) return _fail(_usage);
  final client = http.Client();
  final site = MovieSite(
    client: client,
    cache: Directory('$_workFolder/pages'),
  );
  try {
    await _draft(site, arguments.first, arguments.elementAtOrNull(1));
  } on FormatException catch (error) {
    _fail('Unexpected page content: ${error.message}');
  } on IOException catch (error) {
    _fail('Download failed: $error');
  } on http.ClientException catch (error) {
    _fail('Download failed: $error');
  } finally {
    client.close();
  }
}

Future<void> _draft(MovieSite site, String title, String? year) async {
  final index = MovieIndex.parse(await site.read(MovieSite.movieList));
  final matches = index.search(title, year: year);
  if (matches.length != 1) return _fail(_describe(matches, title));
  final listing = matches.single;
  final page = MoviePage.parse(await site.read(listing.url));
  final draft = File('$_workFolder/${listing.url.pathSegments.first}.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(
      const JsonEncoder.withIndent('  ')
          .convert(MovieDraft.of(listing, page).json),
    );
  stdout.writeln(
    '$listing, jump scares found: ${page.jumpScares.length}\n'
    'Draft: ${draft.path}',
  );
}

String _describe(List<MovieListing> matches, String title) => matches.isEmpty
    ? 'No movie matches "$title"'
    : 'Several movies match "$title". Pass the exact title and year:\n'
          '${matches.map((match) => '  $match').join('\n')}';

void _fail(String message) {
  stderr.writeln(message);
  exitCode = 1;
}
