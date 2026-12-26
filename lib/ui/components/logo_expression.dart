/// The cat expressions the app shows, and the only home of the logo asset
/// names. Every one is the fur-with-chin version, which works on any
/// background (why: #159).
enum LogoExpression {
  normal,
  peeking,
  frustrated,
  confused;

  String get assetPath => 'assets/logo/scaredycat_${name}_fur_chin.svg';
}
