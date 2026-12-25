/// The font families declared under `flutter: fonts:` in a `pubspec.yaml`,
/// read line by line so a missing or malformed section gives an empty list
/// instead of a crash.
List<String> fontFamiliesIn(String pubspec) {
  final family = RegExp(r'^\s*-\s*family:\s*(\S+)\s*$', multiLine: true);
  return [for (final match in family.allMatches(pubspec)) match.group(1)!];
}
