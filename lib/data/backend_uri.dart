abstract final class BackendUri {
  static const environmentKey = 'BACKEND_URL';

  static const _requiredScheme = 'https';
  static const _pathSeparator = '/';

  static Uri parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !_isValidBackend(uri)) {
      throw ArgumentError.value(
        raw,
        environmentKey,
        'must be an absolute https URL with a host and no query or fragment. '
        'Pass --dart-define=$environmentKey=https://<host>/',
      );
    }
    return _withTrailingSlash(uri);
  }

  static bool _isValidBackend(Uri uri) =>
      uri.scheme == _requiredScheme &&
      uri.host.isNotEmpty &&
      !uri.hasQuery &&
      !uri.hasFragment;

  static Uri _withTrailingSlash(Uri uri) => uri.path.endsWith(_pathSeparator)
      ? uri
      : uri.replace(path: '${uri.path}$_pathSeparator');
}
