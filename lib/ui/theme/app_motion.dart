/// Motion tokens. The design allows short fades only, and widgets drop them
/// when the platform asks for reduced motion.
abstract final class AppMotion {
  static const Duration fade = Duration(milliseconds: 150);
}
