import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/movie_index.dart';

String _row(String title, String year) =>
    '<tr>\n<td><a href="https://wheresthejump.com/$year/">$title</a></td>\n'
    '<td>Jaume Balaguer&oacute;, A &amp; B</td>\n<td>$year</td>\n</tr>';

final _index = MovieIndex.parse(
  '<table><tr><th>Movie Name</th><th>Director</th><th>Year</th></tr>'
  '${_row('The Thing', '1982')}${_row('The Thing', '2011')}'
  '${_row('It', '2017')}${_row('It Follows', '2014')}'
  '${_row('Freddy&#8217;s Dead', '1991')}</table>',
);

List<String> _search(String title, {String? year}) => [
  for (final match in _index.search(title, year: year))
    '${match.title} ${match.year}',
];

void main() {
  test('reads every row but the header', () {
    expect(_index.listings, hasLength(5));
    expect(_index.listings.first.url.path, '/1982/');
    expect(_index.listings.first.director, endsWith('A & B'));
  });

  test('an exact title wins over titles that contain it', () {
    expect(_search('it'), ['It 2017']);
  });

  test('ignores case, punctuation and a leading article', () {
    expect(_search('thing', year: '1982'), ['The Thing 1982']);
    expect(_search("freddy's dead"), ['Freddy’s Dead 1991']);
  });

  test('returns every remake when no year is given', () {
    expect(_search('The Thing'), ['The Thing 1982', 'The Thing 2011']);
  });

  test('falls back to titles that contain the words', () {
    expect(_search('follows'), ['It Follows 2014']);
  });

  test('finds nothing for an unknown or blank title', () {
    expect(_search('Jaws'), isEmpty);
    expect(_search(' ! '), isEmpty);
  });
}
