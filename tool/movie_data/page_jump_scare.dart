import 'html_text.dart';

/// One jump scare as a movie page lists it.
class PageJumpScare {
  const PageJumpScare({
    required this.time,
    required this.isMajor,
    required this.sourceDescription,
  });

  /// `h:mm:ss`, the format of the app's movie data.
  final String time;
  final bool isMajor;

  /// The site's own text. It is copyrighted, so it never goes into the app.
  final String sourceDescription;

  static final _scare = RegExp(r'^(\d{1,2}):(\d{2}):(\d{2})\s*[–—-]?\s*(.*)$');
  static final _bold = RegExp(r'<(strong|b)\b');

  /// Null when [paragraph] doesn't start with a time.
  static PageJumpScare? tryParse(String paragraph) {
    final match = _scare.firstMatch(HtmlText.of(paragraph));
    if (match == null) return null;
    return PageJumpScare(
      time: '${int.parse(match[1]!)}:${match[2]}:${match[3]}',
      isMajor: _bold.hasMatch(paragraph),
      sourceDescription: match[4]!,
    );
  }
}
