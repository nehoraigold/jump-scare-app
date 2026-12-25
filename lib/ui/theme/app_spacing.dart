/// Spacing tokens: the scale from `docs/DESIGN.md`, plus the semantic roles
/// widgets use. The roles keep today's values until the screen redesigns
/// (#51 to #55) move each screen onto the scale.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Space between a screen's edge and its content.
  static const double screenEdge = 20;

  /// Space between stacked elements inside one block.
  static const double stackGap = md;

  /// Space above the About screen's content.
  static const double screenTop = 100;
}
