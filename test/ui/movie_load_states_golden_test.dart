// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/components/movie_list_loading_view.dart';
import 'package:jump_scare_app/components/movie_load_error_view.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';

const _surfaceSize = Size(360, 640);
const _textScales = {'1x': 1.0, '2x': 2.0};
const _spinnerSettle = Duration(milliseconds: 500);

final _states = <String, Widget>{
  'loading': const MovieListLoadingView(),
  'error_network':
      MovieLoadErrorView(const MovieNetworkFailure(), onRetry: () {}),
  'error_server':
      MovieLoadErrorView(const MovieServerFailure(503), onRetry: () {}),
  'error_data': MovieLoadErrorView(const MovieDataFailure(), onRetry: () {}),
};

Widget _framed(Widget state, double textScale) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: MediaQuery(
        data: MediaQueryData(
            size: _surfaceSize, textScaler: TextScaler.linear(textScale)),
        child: Scaffold(body: state),
      ),
    );

void main() {
  for (final MapEntry(key: name, value: state) in _states.entries) {
    for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
      testWidgets('AC-31: $name at text scale $scaleName', (tester) async {
        tester.view.physicalSize = _surfaceSize;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_framed(state, scale));
        // Lets the indeterminate spinner draw a visible arc.
        await tester.pump(_spinnerSettle);

        await expectLater(find.byType(MaterialApp),
            matchesGoldenFile('goldens/${name}_$scaleName.png'));
      });
    }
  }
}
