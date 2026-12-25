sealed class MovieLoadFailure implements Exception {
  const MovieLoadFailure();
}

/// Backend unreachable: no connection, DNS or TLS failure, or a timeout.
final class MovieNetworkFailure extends MovieLoadFailure {
  const MovieNetworkFailure();
}

/// Backend answered with a status other than 200.
final class MovieServerFailure extends MovieLoadFailure {
  const MovieServerFailure(this.statusCode);

  final int statusCode;
}

/// Backend answered 200, but the body isn't valid UTF-8 JSON in the expected
/// shape.
final class MovieDataFailure extends MovieLoadFailure {
  const MovieDataFailure();
}
