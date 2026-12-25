/// Shared spacing values, so widgets stop repeating magic numbers.
///
/// `docs/DESIGN.md` has no spacing scale yet. These keep today's values until
/// the designer defines one.
abstract final class AppSpacing {
  /// Space between a screen's edge and its content.
  static const double screenEdge = 20;

  /// Space between stacked elements inside one block.
  static const double stackGap = 16;
}
