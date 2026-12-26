import 'html_text.dart';
import 'page_jump_scare.dart';

/// The facts on one movie's page: its runtime and its jump scares.
class MoviePage {
  const MoviePage({required this.runtime, required this.jumpScares});

  /// Throws [FormatException] when the scares found don't match the count the
  /// page declares, so a layout change can't silently drop a warning.
  factory MoviePage.parse(String html) {
    final page = MoviePage(
      runtime: _parseRuntime(html),
      jumpScares: [
        for (final paragraph in _paragraph.allMatches(html))
          ?PageJumpScare.tryParse(paragraph[1]!),
      ],
    );
    _checkCounts(page, HtmlText.of(html));
    return page;
  }

  /// Null when the page gives none.
  final Duration? runtime;
  final List<PageJumpScare> jumpScares;

  static final _paragraph = RegExp(r'<p\b[^>]*>(.*?)</p>', dotAll: true);
  static final _runtime = RegExp(r'Runtime:\s*(?:</\w+>)?\s*(\d+)\s*min');
  static final _declaredCounts = RegExp(
    r'Jump Scares:\s*(\d+)(?:\s*\((\d+) major, (\d+) minor\))?',
  );

  static Duration? _parseRuntime(String html) {
    final minutes = _runtime.firstMatch(html)?[1];
    return minutes == null ? null : Duration(minutes: int.parse(minutes));
  }

  static void _checkCounts(MoviePage page, String text) {
    final declared = _declaredCounts.firstMatch(text);
    if (declared == null) {
      throw const FormatException('The page declares no jump scare count');
    }
    final found = page.jumpScares.length;
    final majors = page.jumpScares.where((scare) => scare.isMajor).length;
    final expectedMajors = int.tryParse(declared[2] ?? '') ?? majors;
    if (found != int.parse(declared[1]!) || majors != expectedMajors) {
      throw FormatException(
        'Found $found jump scares ($majors major), '
        'but the page declares "${declared[0]}"',
      );
    }
  }
}
