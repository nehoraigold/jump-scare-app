abstract final class JsonField {
  static String? optionalString(Map<String, Object?> json, String key) =>
      switch (json[key]) {
        null => null,
        final String text => text,
        _ => throw FormatException('"$key" must be a string'),
      };
}
