/// Formats [count] as "1 jump scare" or "N jump scares", the one wording the
/// whole app uses for a number of scares.
String formatScareCount(int count) =>
    count == 1 ? '1 jump scare' : '$count jump scares';
