import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback_phase.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

void main() {
  test('AC-11: each phase has the label the hero has always shown', () {
    expect(PlaybackPhase.values.map(PlaybackPhaseLabel.of), [
      'Next warning in',
      'Next warning in',
      'Jump scare now',
      'No more warnings',
      'Paused',
      'The movie is over',
    ]);
  });
}
