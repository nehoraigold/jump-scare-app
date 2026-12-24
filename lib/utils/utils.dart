String durationToString(Duration duration) {
  final str = duration.toString();
  return str.substring(0, str.length - 7);
}
