// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:jump_scare_app/ui/theme/app_spacing.dart';

class MovieListLoadingView extends StatelessWidget {
  const MovieListLoadingView({super.key});

  static const message = 'Loading movies...';

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(semanticsLabel: message),
          SizedBox(height: AppSpacing.stackGap),
          // The indicator already announces the message to screen readers.
          ExcludeSemantics(child: Text(message, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
