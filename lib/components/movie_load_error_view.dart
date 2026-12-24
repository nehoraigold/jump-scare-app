// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:jump_scare_app/domain/movie_load_failure.dart';

class MovieLoadErrorView extends StatelessWidget {
  const MovieLoadErrorView(this.failure, {super.key});

  final MovieLoadFailure failure;

  static const _padding = EdgeInsets.all(20.0);
  static const _networkMessage =
      "Can't reach the movie server. Check your connection and try again.";
  static const _dataMessage =
      "We couldn't read the movie list. Please try again later.";

  static String _serverMessage(int statusCode) =>
      'The movie server had a problem (error $statusCode). '
      'Please try again later.';

  String get _message => switch (failure) {
        MovieNetworkFailure() => _networkMessage,
        MovieServerFailure(:final statusCode) => _serverMessage(statusCode),
        MovieDataFailure() => _dataMessage,
      };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: _padding,
        child: Text(_message, textAlign: TextAlign.center),
      ),
    );
  }
}
