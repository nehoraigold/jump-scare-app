import 'package:flutter/services.dart';

/// Supplies font files grouped by the family name that text styles use.
abstract interface class FontSource {
  Future<Map<String, List<ByteData>>> read();
}
