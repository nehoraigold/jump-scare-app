/// Plain text from the small, regular HTML fragments of a movie page.
abstract final class HtmlText {
  static final _tag = RegExp('<[^>]*>');
  static final _whitespace = RegExp(r'\s+');
  static final _entity = RegExp(r'&(#x[0-9a-fA-F]+|#\d+|\w+);');

  static const _namedEntities = {
    'amp': '&',
    'apos': "'",
    'gt': '>',
    'hellip': '…',
    'ldquo': '“',
    'lsquo': '‘',
    'lt': '<',
    'mdash': '—',
    'nbsp': ' ',
    'ndash': '–',
    'quot': '"',
    'rdquo': '”',
    'rsquo': '’',
  };

  static String of(String html) => html
      .replaceAll(_tag, '')
      .replaceAllMapped(_entity, _decode)
      .replaceAll(_whitespace, ' ')
      .trim();

  // An unknown entity is kept as written, so it stands out in the draft.
  static String _decode(Match match) {
    final name = match[1]!;
    if (name.startsWith('#x')) return _character(name.substring(2), radix: 16);
    if (name.startsWith('#')) return _character(name.substring(1), radix: 10);
    return _namedEntities[name] ?? match[0]!;
  }

  static String _character(String digits, {required int radix}) =>
      String.fromCharCode(int.parse(digits, radix: radix));
}
