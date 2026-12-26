import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/movie_page.dart';

const _minor =
    '<p>00:03:36 <span class="spoilerdescription">– A bang.</span></p>';
const _major =
    '<p><strong>01:40:38 <span>– The girl&#8217;s closet.</span></strong></p>';

String _page({required String counts, String scares = '$_minor\n$_major'}) =>
    '<p><strong>Jump Scares:</strong> $counts</p>'
    '<p><strong>Runtime:</strong> 112 minutes</p>'
    '$scares<p><em>(Major jump scares in bold)</em></p>';

void main() {
  test('reads the runtime and each scare, with bold ones as major', () {
    final page = MoviePage.parse(_page(counts: '2 (1 major, 1 minor)'));

    expect(page.runtime, const Duration(minutes: 112));
    expect(
      [for (final it in page.jumpScares) (it.time, it.isMajor)],
      [('0:03:36', false), ('1:40:38', true)],
    );
    expect(page.jumpScares.last.sourceDescription, 'The girl’s closet.');
  });

  test('a page may declare no scares and no runtime', () {
    final page = MoviePage.parse('<p><strong>Jump Scares:</strong> 0</p>');

    expect(page.jumpScares, isEmpty);
    expect(page.runtime, isNull);
  });

  test('rejects a page whose scares do not match its declared count', () {
    for (final counts in ['3 (1 major, 2 minor)', '2 (0 major, 2 minor)']) {
      expect(
        () => MoviePage.parse(_page(counts: counts)),
        throwsFormatException,
        reason: counts,
      );
    }
  });

  test('rejects a page that declares no count', () {
    expect(() => MoviePage.parse('<p>Not found</p>'), throwsFormatException);
  });
}
