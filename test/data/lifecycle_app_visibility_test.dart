import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/lifecycle_app_visibility.dart';

void main() {
  group('AC-21: LifecycleAppVisibility', () {
    test('a state not yet reported counts as visible', () {
      expect(LifecycleAppVisibility.isShown(null), isTrue);
      expect(
        LifecycleAppVisibility.isShown(AppLifecycleState.detached),
        isFalse,
      );
    });

    const visibleAtStart = {
      AppLifecycleState.resumed: true,
      AppLifecycleState.inactive: true,
      AppLifecycleState.hidden: false,
      AppLifecycleState.paused: false,
    };
    for (final MapEntry(key: state, value: isVisible)
        in visibleAtStart.entries) {
      testWidgets('starting $state is visible: $isVisible', (tester) async {
        _moveTo(tester, state);
        final visibility = LifecycleAppVisibility(binding: tester.binding);
        addTearDown(visibility.dispose);

        expect(visibility.isVisible, isVisible);
      });
    }

    testWidgets('hiding and showing tell the listener', (tester) async {
      _moveTo(tester, AppLifecycleState.resumed);
      final visibility = LifecycleAppVisibility(binding: tester.binding);
      addTearDown(visibility.dispose);
      final seen = <bool>[];
      visibility.onChanged = () => seen.add(visibility.isVisible);

      _moveTo(tester, AppLifecycleState.hidden);
      _moveTo(tester, AppLifecycleState.resumed);

      expect(seen, [false, true]);
    });

    testWidgets('inactive alone, as under Control Center, stays visible', (
      tester,
    ) async {
      _moveTo(tester, AppLifecycleState.resumed);
      final visibility = LifecycleAppVisibility(binding: tester.binding);
      addTearDown(visibility.dispose);
      var changes = 0;
      visibility.onChanged = () => changes++;

      _moveTo(tester, AppLifecycleState.inactive);

      expect(visibility.isVisible, isTrue);
      expect(changes, 0);
    });

    testWidgets('dispose stops the callbacks', (tester) async {
      _moveTo(tester, AppLifecycleState.resumed);
      final visibility = LifecycleAppVisibility(binding: tester.binding);
      var changes = 0;
      visibility.onChanged = () => changes++;
      visibility.dispose();

      _moveTo(tester, AppLifecycleState.hidden);

      expect(changes, 0);
    });
  });
}

/// Walks the lifecycle to [target] one legal step at a time, as the
/// platform does.
void _moveTo(WidgetTester tester, AppLifecycleState target) {
  const order = [
    AppLifecycleState.resumed,
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  final current = tester.binding.lifecycleState ?? AppLifecycleState.resumed;
  var index = order.indexOf(current);
  final targetIndex = order.indexOf(target);
  if (tester.binding.lifecycleState == null) {
    tester.binding.handleAppLifecycleStateChanged(order[index]);
  }
  while (index != targetIndex) {
    index += targetIndex > index ? 1 : -1;
    tester.binding.handleAppLifecycleStateChanged(order[index]);
  }
}
