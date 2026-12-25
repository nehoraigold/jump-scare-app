// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';

class MovieLoadErrorView extends StatelessWidget {
  const MovieLoadErrorView(this.failure, {required this.onRetry, super.key});

  final MovieLoadFailure failure;
  final VoidCallback onRetry;

  static const retryLabel = 'Retry';
  static const _iconSize = 48.0;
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
    // Scrolls so the message never clips at large text scales.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenEdge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: _iconSize),
            const SizedBox(height: AppSpacing.stackGap),
            Semantics(
              liveRegion: true,
              child: Text(_message, textAlign: TextAlign.center),
            ),
            const SizedBox(height: AppSpacing.stackGap),
            FilledButton(onPressed: onRetry, child: const Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}
