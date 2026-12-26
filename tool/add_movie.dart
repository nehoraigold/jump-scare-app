import 'dart:convert';
import 'dart:io';

import 'movie_data/movie_catalog.dart';
import 'movie_data/movie_draft.dart';

const _catalogPath = 'assets/movies.json';
const _usage = 'Usage: dart run tool/add_movie.dart <draft.json>...';

/// Adds finished drafts to the bundled movie data. Changes nothing unless
/// every draft is finished.
void main(List<String> draftPaths) {
  if (draftPaths.isEmpty) return _fail(_usage);
  final drafts = {for (final path in draftPaths) path: _read(path)};
  final problems = [
    for (final MapEntry(key: path, value: draft) in drafts.entries)
      for (final problem in draft.problems) '$path: $problem',
  ];
  if (problems.isNotEmpty) return _fail(problems.join('\n'));
  final file = File(_catalogPath);
  final catalog = drafts.values.fold(
    MovieCatalog.parse(file.readAsStringSync()),
    (catalog, draft) => catalog.add(draft.toMovie()),
  );
  file.writeAsStringSync(catalog.render());
  stdout.writeln('$_catalogPath now has ${catalog.movies.length} movies');
}

MovieDraft _read(String path) => MovieDraft(
  jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>,
);

void _fail(String message) {
  stderr.writeln(message);
  exitCode = 1;
}
