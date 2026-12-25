import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/ui/components/movie_list_loading_view.dart';
import 'package:jump_scare_app/ui/components/movie_load_error_view.dart';
import 'package:material_ui/material_ui.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};
const _spinnerSettle = Duration(milliseconds: 500);

final _states = <String, Widget>{
  'loading': const MovieListLoadingView(),
  'error_network': MovieLoadErrorView(
    const MovieNetworkFailure(),
    onRetry: () {},
  ),
  'error_server': MovieLoadErrorView(
    const MovieServerFailure(503),
    onRetry: () {},
  ),
  'error_data': MovieLoadErrorView(const MovieDataFailure(), onRetry: () {}),
};

const _criteria = {
  'loading': 'AC-17',
  'error_network': 'AC-18',
  'error_server': 'AC-19',
  'error_data': 'AC-20',
};

void main() {
  for (final MapEntry(key: name, value: state) in _states.entries) {
    for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
      testGolden(
        '${_criteria[name]} (#107): $name at text scale $scaleName',
        goldenFile: 'goldens/${name}_$scaleName.png',
        pumpState: (tester) async {
          await tester.pumpWidget(GoldenFrame(state, textScale: scale));
          // A fixed pump, not a settle: the indeterminate spinner never
          // settles, and this lets it draw a visible arc.
          await tester.pump(_spinnerSettle);
        },
      );
    }
  }
}
