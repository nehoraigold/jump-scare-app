import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/app_shell.dart';
import 'package:jump_scare_app/ui/navigation/app_destination.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';
import 'package:jump_scare_app/ui/screens/movies_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/sample_movies.dart';
import 'app_harness.dart';
import 'material_app_harness.dart';

AppDestination _fake(String label, IconData icon) => AppDestination(
  label: label,
  icon: icon,
  selectedIcon: icon,
  builder: (_) => Text('$label screen'),
);

final _two = [_fake('One', Icons.looks_one), _fake('Two', Icons.looks_two)];

int _selectedIndex(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pump();
}

void main() {
  testWidgets('AC-5: tapping About then Movies switches tabs', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await _tapTab(tester, 'About');
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
    expect(_selectedIndex(tester), 1);

    await _tapTab(tester, 'Movies');
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.byType(AboutScreen), findsNothing);
    expect(_selectedIndex(tester), 0);
  });

  testWidgets('AC-6: the bar shows exactly the given destinations', (
    tester,
  ) async {
    await pumpInMaterialApp(tester, AppShell(destinations: _two));

    expect(find.byType(NavigationDestination), findsNWidgets(2));
    expect(find.byIcon(Icons.looks_one), findsOneWidget);
    expect(find.byIcon(Icons.looks_two), findsOneWidget);
    expect(find.text('One screen'), findsOneWidget);

    await _tapTab(tester, 'Two');

    expect(find.text('Two screen'), findsOneWidget);
    expect(find.text('One screen'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-6: three destinations render three entries', (tester) async {
    final three = [..._two, _fake('Three', Icons.looks_3)];
    await pumpInMaterialApp(tester, AppShell(destinations: three));

    expect(find.byType(NavigationDestination), findsNWidgets(3));
    await _tapTab(tester, 'Three');

    expect(find.text('Three screen'), findsOneWidget);
    expect(_selectedIndex(tester), 2);
    expect(tester.takeException(), isNull);
  });
}
