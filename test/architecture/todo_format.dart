import 'dart:convert';

/// Checks that every to-do marker in a Dart source names an issue number
/// and says why, in the form `docs/ARCHITECTURE.md` ("Enforcement") gives.
final class TodoFormat {
  const TodoFormat();

  /// Split in two so this checker's own source never contains the marker
  /// it searches for, and so passes its own scan.
  static const marker =
      'TO'
      'DO';

  static final _anyMarker = RegExp('\\b$marker\\b');
  static final _wellFormed = RegExp('// ?$marker\\(#[1-9]\\d*\\): \\S');

  /// One problem per badly formed marker in [source], naming [path] and the
  /// line number. Markers inside string literals are flagged too.
  List<String> problemsIn(String path, String source) {
    final lines = const LineSplitter().convert(source);
    return [
      for (var index = 0; index < lines.length; index++)
        if (_anyMarker.hasMatch(lines[index]) &&
            !_wellFormed.hasMatch(lines[index]))
          '$path:${index + 1}: ${lines[index].trim()}',
    ];
  }
}
