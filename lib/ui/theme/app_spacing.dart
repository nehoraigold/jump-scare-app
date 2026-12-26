/// Spacing tokens: the spacing scale and the layout roles built on it. The
/// values live only here: `docs/DESIGN.md` describes what each role is for.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Space between a screen's edge and its content.
  static const double screenEdge = 20;

  /// Space between blocks stacked in a column or list.
  static const double stackGap = md;

  /// Space above and below a floating bar, such as its gap to the nav bar.
  static const double floatingBarGap = 12;
}
